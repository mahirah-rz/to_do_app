import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyTaskPage extends StatefulWidget {
  const MyTaskPage({super.key});

  @override
  State<MyTaskPage> createState() => _MyTaskPageState();
}

class _MyTaskPageState extends State<MyTaskPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final _supabase = Supabase.instance.client;

  late Stream<List<Map<String, dynamic>>> _tasksStream;
  String _selectedCategory = 'all';

  @override
  void initState() {
    super.initState();
    final user = _supabase.auth.currentUser;
    if (user != null) {
      _tasksStream = _supabase
          .from('tasks')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id);
    } else {
      _tasksStream = Stream.value([]);
    }
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.removeListener(() => setState(() {}));
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showMessage("Title is required!");
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) return;

    
    String category = 'personal';
    String? dueDate;

    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 241, 183, 216),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color.fromARGB(255, 120, 66, 62), width: 2),
        ),
        title: Text("Add Details", style: GoogleFonts.lobster(fontSize: 20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: "Category"),
              items: const [
                DropdownMenuItem(value: 'personal', child: Text('Personal')),
                DropdownMenuItem(value: 'work', child: Text('Work')),
              ],
              onChanged: (val) => setState(() => category = val!),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 149, 83, 123)),
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (date != null) {
                  setState(() => dueDate = date.toIso8601String());
                }
              },
              child: Text(dueDate != null ? 'Set: ${_formatDate(dueDate!)}' : 'Set Due Date'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 149, 83, 123)),
            onPressed: () {
              Navigator.pop(context);
              _insertTask(title, _descController.text.trim(), category, dueDate, user.id);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> _insertTask(String title, String desc, String category, String? dueDate, String userId) async {
    await _supabase.from('tasks').insert({
      'title': title,
      'description': desc,
      'is_done': false,
      'user_id': userId,
      'category': category,
      'due_date': dueDate,
    });
    _titleController.clear();
    _descController.clear();
    _showMessage("Task added!");
  }

  
  List<Map<String, dynamic>> _filterTasks(List<Map<String, dynamic>> tasks) {
    final search = _searchController.text.toLowerCase();
    return tasks.where((task) {
      final matchesSearch = (task['title'] as String?)?.toLowerCase().contains(search) == true ||
                            (task['description'] as String?)?.toLowerCase().contains(search) == true;
      final matchesCategory = _selectedCategory == 'all' || task['category'] == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> _toggleDone(int taskId, bool isDone) async {
    await _supabase.from('tasks').update({'is_done': !isDone}).eq('id', taskId);
    _showMessage(isDone ? "Task undone!" : "Task completed!");
  }

  Future<void> _deleteTask(int taskId) async {
    await _supabase.from('tasks').delete().eq('id', taskId);
    _showMessage("Task deleted!");
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatDate(String isoString) {
    final date = DateTime.tryParse(isoString);
    if (date == null) return isoString;
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        foregroundColor: const Color.fromARGB(255, 205, 233, 237),
        title: Text("My Tasks", style: GoogleFonts.lobster(fontSize: 26)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search tasks...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text("Show: ", style: GoogleFonts.roboto(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = 'all'),
                  style: TextButton.styleFrom(
                    backgroundColor: _selectedCategory == 'all' 
                        ? const Color.fromARGB(255, 149, 83, 123) 
                        : null,
                    foregroundColor: _selectedCategory == 'all' 
                        ? Colors.white 
                        : const Color.fromARGB(255, 149, 83, 123),
                  ),
                  child: const Text("All"),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = 'personal'),
                  style: TextButton.styleFrom(
                    backgroundColor: _selectedCategory == 'personal' 
                        ? const Color.fromARGB(255, 149, 83, 123) 
                        : null,
                    foregroundColor: _selectedCategory == 'personal' 
                        ? Colors.white 
                        : const Color.fromARGB(255, 149, 83, 123),
                  ),
                  child: const Text("Personal"),
                ),
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = 'work'),
                  style: TextButton.styleFrom(
                    backgroundColor: _selectedCategory == 'work' 
                        ? const Color.fromARGB(255, 149, 83, 123) 
                        : null,
                    foregroundColor: _selectedCategory == 'work' 
                        ? Colors.white 
                        : const Color.fromARGB(255, 149, 83, 123),
                  ),
                  child: const Text("Work"),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _tasksStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tasks = _filterTasks(snapshot.data ?? []);
                if (tasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.checklist, size: 60, color: const Color.fromARGB(255, 205, 233, 237)),
                        const SizedBox(height: 20),
                        Text(
                          "No tasks found",
                          style: GoogleFonts.roboto(fontSize: 18, color: Colors.white70),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final id = task['id'];
                    final title = task['title'];
                    final desc = task['description'];
                    final isDone = task['is_done'] as bool;
                    final category = task['category'] ?? 'personal';
                    final dueDate = task['due_date'] as String?;

                    return Card(
                      color: const Color.fromARGB(255, 241, 183, 216),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        side: const BorderSide(color: Color.fromARGB(255, 120, 66, 62)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isDone,
                              onChanged: (value) => _toggleDone(id, isDone),
                              activeColor: const Color.fromARGB(255, 149, 83, 123),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                 
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: GoogleFonts.roboto(
                                            fontSize: 16,
                                            decoration: isDone ? TextDecoration.lineThrough : null,
                                            color: isDone ? Colors.grey : Colors.black,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: category == 'work' ? Colors.blue : Colors.green,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          category.toUpperCase(),
                                          style: const TextStyle(color: Colors.white, fontSize: 10),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (desc != null && desc.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(desc, style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey)),
                                    ),
                                  
                                  if (dueDate != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.calendar_today, size: 14, color: Colors.orange),
                                          const SizedBox(width: 4),
                                          Text('Due: ${_formatDate(dueDate)}', style: const TextStyle(color: Colors.orange, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(icon: const Icon(Icons.edit, color: Colors.brown), onPressed: () => _showEditDialog(id, task)),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _showDeleteDialog(id)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        child: const Icon(Icons.add),
        onPressed: () => _showAddDialog(),
      ),
    );
  }

 
  void _showAddDialog() {
    _titleController.clear();
    _descController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 241, 183, 216),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color.fromARGB(255, 120, 66, 62), width: 2),
        ),
        title: Text("New Task", style: GoogleFonts.lobster(fontSize: 22), textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(hintText: "Task title *", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(hintText: "Description (optional)", border: OutlineInputBorder()),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: _addTask,
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 149, 83, 123), foregroundColor: Colors.white),
            child: const Text("Next"),
          ),
        ],
      ),
    );
  }

  
  void _showEditDialog(int id, Map<String, dynamic> task) {
    
  }

  void _showDeleteDialog(int id) {
    
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 241, 183, 216),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(color: Color.fromARGB(255, 120, 66, 62), width: 2),
        ),
        title: const Text("Delete Task?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          ElevatedButton(
            onPressed: () {
              _deleteTask(id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }
}