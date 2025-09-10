// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'add_event_page.dart';
// import 'edit_event_page.dart';

// class HomePage extends StatefulWidget {
//   const HomePage({super.key});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   final userId = FirebaseAuth.instance.currentUser!.uid;
//   Timer? _timer;
//   final Set<String> notifiedEventIds = {};

//   @override
//   void initState() {
//     super.initState();
//     _timer = Timer.periodic(const Duration(minutes: 1), (_) {
//       setState(() {});
//     });
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   void _showInAppAlert(String title) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text("⏰ Event Reminder"),
//         content: Text("The event \"$title\" is starting in less than 30 minutes!"),
//         actions: [
//           TextButton(
//             child: const Text("OK"),
//             onPressed: () => Navigator.pop(context),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final eventsRef = FirebaseFirestore.instance
//         .collection('users')
//         .doc(userId)
//         .collection('events');

//     return Scaffold(
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFe0c3fc), Color(0xFF8ec5fc)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: SafeArea(
//           child: Column(
//             children: [
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       "📅 My Events",
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF333366),
//                       ),
//                     ),
//                     IconButton(
//                       icon: const Icon(Icons.logout, color: Colors.redAccent),
//                       onPressed: () async {
//                         await FirebaseAuth.instance.signOut();
//                         Navigator.pop(context);
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: StreamBuilder<QuerySnapshot>(
//                   stream: eventsRef.orderBy('date').snapshots(),
//                   builder: (context, snapshot) {
//                     if (!snapshot.hasData) {
//                       return const Center(child: CircularProgressIndicator());
//                     }

//                     final docs = snapshot.data!.docs;

//                     if (docs.isEmpty) {
//                       return const Center(
//                         child: Text("No events yet! Add one now 🌟",
//                           style: TextStyle(fontSize: 16, color: Colors.black54),
//                         ),
//                       );
//                     }

//                     return ListView.builder(
//                       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                       itemCount: docs.length,
//                       itemBuilder: (context, index) {
//                         final event = docs[index];
//                         final eventDate = DateTime.parse(event['date']);
//                         final now = DateTime.now();
//                         final diff = eventDate.difference(now);

//                         final days = diff.inDays;
//                         final hours = diff.inHours % 24;
//                         final minutes = diff.inMinutes % 60;

//                         final isPast = eventDate.isBefore(now);
//                         final isWithin30Min = diff.inMinutes <= 30 && diff.inMinutes >= 0;

//                         if (isWithin30Min && !notifiedEventIds.contains(event.id)) {
//                           WidgetsBinding.instance.addPostFrameCallback((_) {
//                             _showInAppAlert(event['title']);
//                           });
//                           notifiedEventIds.add(event.id);
//                         }

//                         return Card(
//                           elevation: 6,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           color: isPast ? Colors.grey.shade300 : Colors.white,
//                           child: ListTile(
//                             contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                             title: Text(
//                               event['title'],
//                               style: const TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             subtitle: Text(
//                               isPast
//                                   ? "⛔ Countdown Over"
//                                   : "⏳ $days days, $hours hrs, $minutes mins left",
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w500,
//                                 color: isPast ? Colors.redAccent : Colors.black87,
//                               ),
//                             ),
//                             trailing: PopupMenuButton<String>(
//                               onSelected: (value) {
//                                 if (value == 'delete') {
//                                   event.reference.delete();
//                                 } else if (value == 'edit') {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (_) => EditEventPage(event: event),
//                                     ),
//                                   );
//                                 }
//                               },
//                               itemBuilder: (context) => const [
//                                 PopupMenuItem(value: 'edit', child: Text("Edit")),
//                                 PopupMenuItem(value: 'delete', child: Text("Delete")),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: const Color(0xFF333366),
//         child: const Icon(Icons.add),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => const AddEventPage()),
//           );
//         },
//       ),
//     );
//   }
// }


import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_event_page.dart';
import 'edit_event_page.dart';
import '../auth/login_page.dart'; // Make sure this path is correct

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final userId = FirebaseAuth.instance.currentUser!.uid;
  Timer? _timer;
  final Set<String> notifiedEventIds = {};

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showInAppAlert(String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("⏰ Event Reminder"),
        content: Text("The event \"$title\" is starting in less than 30 minutes!"),
        actions: [
          TextButton(
            child: const Text("OK"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('events');

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFe0c3fc), Color(0xFF8ec5fc)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "📅 My Events",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333366),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.logout, color: Colors.redAccent),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: eventsRef.orderBy('date').snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final docs = snapshot.data!.docs;

                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No events yet! Add one now 🌟",
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final event = docs[index];
                        final eventDate = DateTime.parse(event['date']);
                        final now = DateTime.now();
                        final diff = eventDate.difference(now);

                        final days = diff.inDays;
                        final hours = diff.inHours % 24;
                        final minutes = diff.inMinutes % 60;

                        final isPast = eventDate.isBefore(now);
                        final isWithin30Min = diff.inMinutes <= 30 && diff.inMinutes >= 0;

                        if (isWithin30Min && !notifiedEventIds.contains(event.id)) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _showInAppAlert(event['title']);
                          });
                          notifiedEventIds.add(event.id);
                        }

                        return Card(
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          color: isPast ? Colors.grey.shade300 : Colors.white,
                          child: ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                            title: Text(
                              event['title'],
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              isPast
                                  ? "⛔ Countdown Over"
                                  : "⏳ $days days, $hours hrs, $minutes mins left",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isPast ? Colors.redAccent : Colors.black87,
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'delete') {
                                  event.reference.delete();
                                } else if (value == 'edit') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EditEventPage(event: event),
                                    ),
                                  );
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text("Edit")),
                                PopupMenuItem(value: 'delete', child: Text("Delete")),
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
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF333366),
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEventPage()),
          );
        },
      ),
    );
  }
}
