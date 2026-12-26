import 'dart:async';

import 'package:app_chat/widgets/messages.dart';
import 'package:app_chat/widgets/new_message.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class Chat extends StatefulWidget {
  @override
  _ChatState createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  StreamSubscription<RemoteMessage> _foregroundMessages;
  StreamSubscription<RemoteMessage> _openedMessages;

  @override
  void initState() {
    super.initState();
    final fbm = FirebaseMessaging.instance;
    _foregroundMessages = FirebaseMessaging.onMessage.listen((msg) {
      debugPrint('onMessage...');
    });
    _openedMessages = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      debugPrint('onResume...');
    });
    _configureNotifications(fbm);
  }

  Future<void> _configureNotifications(FirebaseMessaging fbm) async {
    try {
      await fbm.requestPermission();
      await fbm.subscribeToTopic('chat');
      final message = await fbm.getInitialMessage();
      if (message != null) debugPrint('onLaunch...');
    } catch (_) {
      debugPrint('Could not configure chat notifications.');
    }
  }

  @override
  void dispose() {
    _foregroundMessages?.cancel();
    _openedMessages?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Flutter Chat'),
        actions: <Widget>[
          DropdownButtonHideUnderline(
            child: DropdownButton(
              icon: Icon(
                Icons.more_vert,
                color: Theme.of(context).primaryIconTheme.color,
              ),
              items: [
                DropdownMenuItem(
                  value: 'logout',
                  child: Container(
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.exit_to_app),
                        SizedBox(width: 8),
                        Text('Sair'),
                      ],
                    ),
                  ),
                )
              ],
              onChanged: (item) {
                if (item == 'logout') {
                  FirebaseAuth.instance.signOut();
                }
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          child: Column(
            children: <Widget>[
              Expanded(child: Messages()),
              NewMessage(),
            ],
          ),
        ),
      ),
    );
  }
}
