import 'package:flutter/material.dart';
import '../ai/classifier.dart';
import '../database/db_helper.dart';

class ReportScreen extends StatefulWidget {
  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {

  List<Map<String, String>> messages = [];

  TextEditingController messageController = TextEditingController();
  String result = "";

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  Future<void> loadMessages() async {
    final data = await DBHelper.getMessages();

    setState(() {
      messages = data.map((m) => {
        "text": m["text"].toString(),
        "category": m["category"].toString(),
      }).toList();
    });
  }

 Future<void> analyzeMessage() async {

  String message = messageController.text.trim();

  if (message.isEmpty) {
    setState(() {
      result = "⚠️ Please enter a message";
    });
    return;
  }

  print("User Message: $message");

  String category = classifyEmergency(message);

  print("Detected Category: $category");

  await DBHelper.insertMessage(message, category);

  setState(() {

    result = category;

    messages.insert(0, {
      "text": message,
      "category": category
    });

    messageController.clear();
  });
}

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Report Emergency"),
        backgroundColor: Colors.red,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          children: [

            TextField(
              controller: messageController,
              decoration: InputDecoration(
                labelText: "Describe the emergency",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: analyzeMessage,
              child: Text("Analyze with AI"),
            ),

            SizedBox(height: 20),

            Text(
              result,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            SizedBox(height: 20),

            Expanded(
              child: ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {

                  return Card(
                    child: ListTile(
                      title: Text(messages[index]["text"]!),
                      subtitle: Text(messages[index]["category"]!),
                    ),
                  );

                },
              ),
            )

          ],
        ),
      ),
    );
  }
}