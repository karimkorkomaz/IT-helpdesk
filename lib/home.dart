
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'tree.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String category = ''; // the selected category, empty means no category selected yet
  String nodeId = ''; // id of the current node in the tree
  List<String> steps = []; // the answers of the user, used in the ticket summary
  String issue = ''; // the issue description entered by the user
  int ticketNumber = 0; // the ticket number, created when the problem is escalated

  void selectCategory(Category c) {
    // called when the user presses on a category button
    setState(() {
      category = c.name;
      nodeId = c.firstNode;
      steps = [];
    });
  }

  void answer(bool yes) {
    // called when the user presses Yes/No or It worked!/Still not solved?
    Node node = tree[nodeId]!;
    setState(() {
      String answerText = yes ? 'Yes' : 'No';
      // save the answer so that the ticket lists every step already tried
      steps.add('${steps.length + 1}. ${node.step} → $answerText');
      // move to the next node
      if (yes) {
        nodeId = node.yes!;
      }
      else {
        nodeId = node.no!;
      }
      // create a ticket number if the problem is not solved
      if (nodeId == 'escalate') {
        ticketNumber = 1000 + Random().nextInt(9000);
      }
    });
  }

  void contactIT() {
    // called when the user can't find his problem in the categories
    setState(() {
      category = 'Other';
      nodeId = 'escalate';
      steps = [];
      ticketNumber = 1000 + Random().nextInt(9000);
    });
  }

  void updateIssue(String text) {
    // called every time the text in the issue TextField changes
    setState(() {
      issue = text;
    });
  }

  void startNewIssue() {
    // go back to the first page
    setState(() {
      category = '';
      nodeId = '';
      steps = [];
      issue = '';
    });
  }

  String getSummary() {
    // builds the ticket summary text
    String summary = 'Ticket #IT-$ticketNumber\n';
    summary += 'Category: $category\n';
    if (issue.trim() == '') {
      summary += 'Issue: Not described\n';
    }
    else {
      summary += 'Issue: $issue\n';
    }
    summary += 'Steps tried:\n';
    if (steps.isEmpty) {
      summary += 'None';
    }
    else {
      summary += steps.join('\n');
    }
    return summary;
  }

  void copyTicket() {
    // copy the ticket summary to the clipboard and show a message
    Clipboard.setData(ClipboardData(text: getSummary()));
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ticket copied to clipboard')));
  }

  // page 1: select a category
  Widget categoriesPage() {
    return Column(children: [
      const SizedBox(height: 30.0),
      const Icon(Icons.support_agent, size: 80.0, color: Colors.blue),
      const SizedBox(height: 10.0),
      const Text("What's the problem?", style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5.0),
      const Text('Pick a category to start', style: TextStyle(fontSize: 18.0, color: Colors.grey)),
      const SizedBox(height: 20.0),
      // we use 2 Row widgets to arrange the 4 categories in a 2 x 2 grid
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CategoryTile(category: categories[0], f: selectCategory),
          const SizedBox(width: 15.0),
          CategoryTile(category: categories[1], f: selectCategory),
        ],
      ),
      const SizedBox(height: 15.0),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CategoryTile(category: categories[2], f: selectCategory),
          const SizedBox(width: 15.0),
          CategoryTile(category: categories[3], f: selectCategory),
        ],
      ),
      const SizedBox(height: 20.0),
      Container(width: 295.0,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: TextButton(onPressed: () { contactIT(); },
            child: const Text("Can't find it? Contact IT",
                style: TextStyle(fontSize: 16.0, color: Color(0xFF64748B)))),
      ),
    ]);
  }

  // page 2: a yes/no question
  Widget questionPage() {
    Node node = tree[nodeId]!;
    return Column(children: [
      const SizedBox(height: 30.0),
      Text(category.toUpperCase(), style: const TextStyle(fontSize: 18.0, color: Colors.blue, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5.0),
      Text('Step ${steps.length + 1} of 3', style: const TextStyle(fontSize: 16.0, color: Colors.grey)),
      const SizedBox(height: 30.0),
      SizedBox(width: 300.0,
        child: Text(node.question, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold)),
      ),
      const SizedBox(height: 30.0),
      MyButton(text: 'Yes', color: Colors.green, f: () { answer(true); }),
      const SizedBox(height: 10.0),
      MyButton(text: 'No', color: Colors.red, f: () { answer(false); }),
      const SizedBox(height: 30.0),
      // display the steps the user already answered
      Column(children: steps.map<Widget>((String s) {
        return Text('Done: $s', style: const TextStyle(fontSize: 16.0, color: Colors.grey));
      }).toList()),
    ]);
  }

  // page 3: a suggested fix
  Widget fixPage() {
    Node node = tree[nodeId]!;
    return Column(children: [
      const SizedBox(height: 30.0),
      Text('Step ${steps.length + 1} of 3', style: const TextStyle(fontSize: 16.0, color: Colors.grey)),
      const SizedBox(height: 10.0),
      const Icon(Icons.build, size: 60.0, color: Colors.orange),
      const SizedBox(height: 10.0),
      const Text('Try this fix', style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20.0),
      Container(width: 300.0,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Text(node.question, style: const TextStyle(fontSize: 18.0)),
      ),
      const SizedBox(height: 30.0),
      MyButton(text: 'It worked!', color: Colors.green, f: () { answer(true); }),
      const SizedBox(height: 10.0),
      MyButton(text: 'Still not solved?', color: Colors.red, f: () { answer(false); }),
    ]);
  }

  // page 4: the problem is solved
  Widget solvedPage() {
    return Column(children: [
      const SizedBox(height: 60.0),
      const Icon(Icons.check_circle, size: 100.0, color: Colors.green),
      const SizedBox(height: 20.0),
      const Text('Problem solved!', style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10.0),
      const Text('No ticket needed.', style: TextStyle(fontSize: 18.0, color: Colors.grey)),
      const SizedBox(height: 30.0),
      MyButton(text: 'Start new issue', color: Colors.blue, f: startNewIssue),
    ]);
  }

  // page 5: the ticket summary
  Widget ticketPage() {
    return Column(children: [
      const SizedBox(height: 30.0),
      const Text('Ticket summary', style: TextStyle(fontSize: 25.0, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20.0),
      MyTextField(hint: 'Describe your issue', f: updateIssue),
      const SizedBox(height: 20.0),
      Container(width: 300.0,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Text(getSummary(), style: const TextStyle(fontSize: 16.0)),
      ),
      const SizedBox(height: 20.0),
      MyButton(text: 'Copy to clipboard', color: Colors.blue, f: copyTicket),
      const SizedBox(height: 10.0),
      MyButton(text: 'Start new issue', color: Colors.grey, f: startNewIssue),
      const SizedBox(height: 20.0),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    // choose which page to display depending on the state
    Widget page;
    if (category == '') {
      page = categoriesPage();
    }
    else if (nodeId == 'solved') {
      page = solvedPage();
    }
    else if (nodeId == 'escalate') {
      page = ticketPage();
    }
    else if (tree[nodeId]!.isFix) {
      page = fixPage();
    }
    else {
      page = questionPage();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('IT Helpdesk'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E3A5F),
        foregroundColor: Colors.white,
      ),
      // SingleChildScrollView allows the page to scroll when it is bigger than the screen
      body: SingleChildScrollView(
        child: Center(child: page),
      ),
    );
  }
}

/*
Below are the custom widgets of the application.
We created them so that we can use the same design many times in our project.
*/

// a tile that displays a category: an icon inside a colored circle and the name below it
class CategoryTile extends StatelessWidget {
  final Category category; // the category displayed in the tile
  final Function(Category) f; // callback function to return the selected category to the home page
  const CategoryTile({required this.category, required this.f, super.key});

  @override
  Widget build(BuildContext context) {
    // GestureDetector calls the onTap function when the user presses on the tile
    return GestureDetector(
      onTap: () { f(category); },
      child: Container(width: 140.0, height: 150.0,
        decoration: BoxDecoration(
          color: category.color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 60.0, height: 60.0,
              decoration: BoxDecoration(color: category.color, shape: BoxShape.circle),
              child: Icon(category.icon, color: Colors.white, size: 30.0),
            ),
            const SizedBox(height: 15.0),
            Text(category.name, style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

// a custom button with a fixed size and a color
class MyButton extends StatelessWidget {
  final String text; // the text of the button
  final Color color; // the background color of the button
  final Function() f; // callback function called when the button is pressed
  const MyButton({required this.text, required this.color, required this.f, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 300.0, height: 50.0,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
        onPressed: () { f(); }, // call the callback function
        child: Text(text, style: const TextStyle(fontSize: 18.0)),
      ),
    );
  }
}

// a custom TextField
class MyTextField extends StatelessWidget {
  final Function(String) f; // hold a variable function
  final String hint; // holds the hintText of the TextField
  const MyTextField({required this.hint, required this.f, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 300.0, height: 50.0,
      child: TextField(
        style: const TextStyle(fontSize: 18.0),
        decoration: InputDecoration(
            border: const OutlineInputBorder(), hintText: hint
        ),
        onChanged: (text) { f(text); }, // call the variable function
      ),
    );
  }
}
	