import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:to_do_app/profile_page.dart';
import 'package:to_do_app/auth/login_page.dart';
import 'package:to_do_app/stateful_widget_page.dart';
import 'package:to_do_app/stateless_widget_page.dart';
import 'package:to_do_app/task_page.dart';
import 'package:to_do_app/upload_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Future<UserData> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  Future<UserData> _fetchUserData() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) {
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      });
      return UserData(name: 'Guest', email: 'guest@example.com', avatarUrl: null);
    }

    
    final profileResponse = await supabase
        .from('profiles')
        .select('username, avatar_url')
        .eq('id', user.id)
        .maybeSingle();

    final name = profileResponse?['username'] ?? user.email?.split('@').first ?? 'User';
    final email = user.email ?? 'No email';
    final avatarUrl = profileResponse?['avatar_url'] as String?;

    return UserData(name: name, email: email, avatarUrl: avatarUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 149, 83, 123),
        foregroundColor: const Color.fromARGB(255, 205, 233, 237),
        title: Text(
          "My To-Do List",
          style: GoogleFonts.lobster(fontSize: 26),
        ),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.person)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        tooltip: "Add",
        elevation: 50,
        child: const Icon(Icons.add),
      ),
      drawer: Drawer(
        child: FutureBuilder<UserData>(
          future: _userDataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Drawer(
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final user = snapshot.data ??
                UserData(name: 'Error', email: 'Loading failed', avatarUrl: null);

            return ListView(
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 149, 83, 123),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                     
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color.fromARGB(255, 238, 218, 237),
                        backgroundImage: user.avatarUrl != null
                            ? NetworkImage(user.avatarUrl!)
                            : null,
                        child: user.avatarUrl == null
                            ? Icon(
                                Icons.person,
                                size: 30,
                                color: const Color.fromARGB(255, 149, 83, 123),
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.name,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                
                ListTile(
                  onTap: () {},
                  leading: const Icon(Icons.home),
                  title: const Text("Home"),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.checklist),
                  title: const Text("My Tasks"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MyTaskPage()),
                    );
                  },
                ),
                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPage()),
                    );
                  },
                  leading: const Icon(Icons.person),
                  title: const Text("Profile"),
                ),
                ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text("Upload Avatar"),
                  onTap: () {
                     Navigator.pop(context);
                     Navigator.push(
                      context,
                       MaterialPageRoute(
                        builder: (context) => UploadPage(
                          onSuccess: () {},
                          ),
                        ),
                    );
                    
                  },
                ),
                ListTile(
                  leading: Icon(Icons.widgets),
                  title: Text("Stateful"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => StatefulWidgetPage()),
                    );
                  },
                ),
                ListTile(
                  leading: Icon(Icons.settings),
                  title: Text("Stateless"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => StatelessWidgetPage()),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            height: 800,
            width: 550,
            margin: EdgeInsets.all(20),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 117, 31, 67),
                  Color.fromARGB(255, 241, 183, 216)
                ],
              ),
              border: Border.all(
                  color: const Color.fromARGB(255, 120, 66, 62), width: 5),
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Column(
              children: [
                SizedBox(height: 50),
                Text(
                  "Lets Complete Some Tasks!",
                  style: GoogleFonts.lobster(textStyle: TextStyle(fontSize: 24)),
                ),
                SizedBox(height: 60),
                Image.asset(
                  'assets/images/download.png',
                  height: 200,
                  fit: BoxFit.fill,
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(255, 241, 187, 168),
                          foregroundColor: Colors.white,
                          fixedSize: Size(120, 20),
                        ),
                        child: Text("Daily"),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                          fixedSize: Size(120, 20),
                        ),
                        child: Text("Weekly"),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.brown,
                          foregroundColor: Colors.white,
                          fixedSize: Size(120, 20),
                        ),
                        child: Text("Monthly"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class UserData {
  final String name;
  final String email;
  final String? avatarUrl; 

  UserData({
    required this.name,
    required this.email,
    this.avatarUrl,
  });
}