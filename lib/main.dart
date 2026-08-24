import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoScreen(),
    );
  }
}

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
  FlutterLocalNotificationsPlugin();
  final TextEditingController controller = TextEditingController();
  bool isDarkMode = false;
  String selectedPriority = "Medium";
  DateTime? selectedDate;
  String searchText = "";
  String selectedCategory = "Work";
  String selectedSort = "None";
  String filterStatus = "All";

  List<Map<String, dynamic>> tasks = [];
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> taskList =
    tasks.map((task) => jsonEncode(task)).toList();

    await prefs.setStringList('tasks', taskList);
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> taskList =
        prefs.getStringList('tasks') ?? [];

    setState(() {
      tasks = taskList
          .map((task) => jsonDecode(task)
      as Map<String, dynamic>)
          .toList();
    });
  }
  double getProgress() {
    if (tasks.isEmpty) return 0;

    int completed =
        tasks.where((task) => task["done"] == true).length;

    return completed / tasks.length;
  }
  Future<void> showNotification(String title) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'todo_channel',
      'Todo Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
    NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      0,
      'Task Reminder',
      title,
      details,
    );
  }

  @override
  void initState() {
    super.initState();

    loadTasks();
    initializeNotifications();
  }
  Future<void> initializeNotifications() async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
    );

    await notificationsPlugin.initialize(settings);
  }

  void addTask() {
    if (controller.text.isNotEmpty) {
      setState(() {
        tasks.add({
          "title": controller.text,
          "done": false,
          "priority": selectedPriority,
          "dueDate": selectedDate?.toString(),
          "category": selectedCategory,
        });
        saveTasks();
      });
      showNotification(controller.text);
      print("Notification Called");

      controller.clear();
    }
  }
  void editTask(int index) {
    TextEditingController editController =
    TextEditingController(
      text: tasks[index]["title"],
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Task"),

          content: TextField(
            controller: editController,
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  tasks[index]["title"] =
                      editController.text;

                  saveTasks();
                });

                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredTasks =
    tasks.where((task) {
      return task["title"]
          .toString()
          .toLowerCase()
          .contains(searchText);
    }).toList();
    if (selectedSort == "A-Z") {
      filteredTasks.sort(
            (a, b) => a["title"].compareTo(b["title"]),
      );
    }

    if (selectedSort == "Z-A") {
      filteredTasks.sort(
            (a, b) => b["title"].compareTo(a["title"]),
      );
    }
    if (filterStatus == "Completed") {
      filteredTasks = filteredTasks
          .where((task) => task["done"] == true)
          .toList();
    }

    if (filterStatus == "Pending") {
      filteredTasks = filteredTasks
          .where((task) => task["done"] == false)
          .toList();
    }
    return Scaffold(
      backgroundColor:
      isDarkMode ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text("My Todo App"),
        actions: [
          IconButton(
            icon: Icon(
              isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              setState(() {
                isDarkMode = !isDarkMode;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    "Total: ${tasks.length}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Done: ${tasks.where((task) => task["done"]).length}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Pending: ${tasks.where((task) => !task["done"]).length}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            TextField(
              decoration: const InputDecoration(
                hintText: "Search tasks...",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),

      const SizedBox(height: 10),
              TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: "Enter task",
                border: OutlineInputBorder(),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      filterStatus = "All";
                    });
                  },
                  child: const Text("All"),
                ),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      filterStatus = "Completed";
                    });
                  },
                  child: const Text("Completed"),
                ),

                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      filterStatus = "Pending";
                    });
                  },
                  child: const Text("Pending"),
                ),
              ],
            ),
            const SizedBox(height: 10),

            Text(
              "Progress: ${(getProgress() * 100).toStringAsFixed(0)}%",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: getProgress(),
              minHeight: 10,
            ),

            const SizedBox(height: 20),

            const SizedBox(height: 10),
            DropdownButton<String>(
              value: selectedCategory,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: "Work",
                  child: Text("💼 Work"),
                ),
                DropdownMenuItem(
                  value: "Study",
                  child: Text("📚 Study"),
                ),
                DropdownMenuItem(
                  value: "Personal",
                  child: Text("❤️ Personal"),
                ),
                DropdownMenuItem(
                  value: "Health",
                  child: Text("🏃 Health"),
                ),
                DropdownMenuItem(
                  value: "None",
                  child: Text("No Sorting"),
                ),
                DropdownMenuItem(
                  value: "Priority",
                  child: Text("Sort by Priority"),
                ),
                DropdownMenuItem(
                  value: "Date",
                  child: Text("Sort by Due Date"),
                ),
                DropdownMenuItem(
                  value: "A-Z",
                  child: Text("Title A-Z"),
                ),
                DropdownMenuItem(
                  value: "Z-A",
                  child: Text("Title Z-A"),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedCategory = value!;
                });
              },
            ),
            ElevatedButton(
              onPressed: () async {
                DateTime? pickedDate =
                await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
                );

                if (pickedDate != null) {
                  setState(() {
                    selectedDate = pickedDate;
                  });
                }
              },
              child: Text(
                selectedDate == null
                    ? "Select Due Date"
                    : selectedDate.toString().split(' ')[0],
              ),
            ),

            const SizedBox(height: 20),


            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                child: Text(
                  "No Tasks Yet",
                  style: TextStyle(fontSize: 20),
                ),
              )
                  : ListView.builder(
                 itemCount: filteredTasks.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color:
                            filteredTasks[index]["priority"] == "High"
                                ? Colors.red
                                : filteredTasks[index]["priority"] == "Medium"
                                ? Colors.orange
                                : Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),

                        Checkbox(
                          value: filteredTasks[index]["done"],
                          onChanged: (value) {
                            setState(() {
                              filteredTasks[index]["done"] = value!;
                              saveTasks();
                            });
                          },
                        ),
                      ],
                    ),
                    title: Text(
                      filteredTasks[index]["title"],
                      style: TextStyle(
                        fontSize: 20,
                        color: isDarkMode ? Colors.white : Colors.black,
                        decoration: filteredTasks[index]["done"]
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(
                      "${filteredTasks[index]["category"] ?? "General"} • ${filteredTasks[index]["dueDate"] ?? "No Date"}",
                      style: TextStyle(
                        color: isDarkMode ? Colors.white70 : Colors.black54,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            editTask(index);
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              tasks.removeAt(index);
                              saveTasks();
                            });
                          },
                        ),

                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),


      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (controller.text.isNotEmpty) {
            addTask();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}