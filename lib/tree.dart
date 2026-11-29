
import 'package:material_ui/material_ui.dart';

class Node {
  final String question; // the question (or the fix) displayed to the user
  final String step; // short text used in the ticket summary
  final String? yes, no; // ids of the next nodes
  final bool isFix; // true if this node is a fix and not a yes/no question
  const Node(this.question, this.step, {this.yes, this.no, this.isFix = false});
}


const tree = <String, Node>{
  // ---------------- Network ----------------
  'net_1': Node('Is Wi-Fi turned on?', 'Wi-Fi turned on',
      yes: 'net_2', no: 'fix_wifi'),
  'net_2': Node('Is airplane mode turned off?', 'Airplane mode off',
      yes: 'net_3', no: 'fix_airplane'),
  'net_3': Node('Restart the router: unplug it for 30 seconds, then plug it back in.',
      'Router restarted', yes: 'solved', no: 'escalate', isFix: true),
  'fix_wifi': Node('Turn on Wi-Fi from the taskbar and connect to the office network.',
      'Wi-Fi switched on', yes: 'solved', no: 'escalate', isFix: true),
  'fix_airplane': Node('Turn off airplane mode from the taskbar or the settings.',
      'Airplane mode switched off', yes: 'solved', no: 'escalate', isFix: true),

  // ---------------- Printer ----------------
  'prn_1': Node('Is the printer turned on with no error light?', 'Printer on, no error',
      yes: 'prn_2', no: 'fix_power'),
  'prn_2': Node('Does the printer have paper and no paper jam?', 'Paper loaded, no jam',
      yes: 'prn_3', no: 'fix_paper'),
  'prn_3': Node('Remove the printer from Settings > Printers, then add it again.',
      'Printer re-added', yes: 'solved', no: 'escalate', isFix: true),
  'fix_power': Node('Turn the printer off, wait 10 seconds, then turn it on again.',
      'Printer restarted', yes: 'solved', no: 'escalate', isFix: true),
  'fix_paper': Node('Load paper in the tray and open the cover to remove any stuck paper.',
      'Paper loaded / jam cleared', yes: 'solved', no: 'escalate', isFix: true),

  // ---------------- Account / Password ----------------
  'acc_1': Node('Is Caps Lock turned off?', 'Caps Lock off',
      yes: 'acc_2', no: 'fix_caps'),
  'acc_2': Node('Is your account unlocked (no "account locked" message)?', 'Account not locked',
      yes: 'acc_3', no: 'fix_locked'),
  'acc_3': Node('Reset your password from the company password reset page.',
      'Password reset', yes: 'solved', no: 'escalate', isFix: true),
  'fix_caps': Node('Turn off Caps Lock and type your password again.',
      'Caps Lock switched off', yes: 'solved', no: 'escalate', isFix: true),
  'fix_locked': Node('Wait 15 minutes for the account to unlock, then sign in again.',
      'Waited for account unlock', yes: 'solved', no: 'escalate', isFix: true),

  // ---------------- Performance ----------------
  'perf_1': Node('Have you restarted the computer today?', 'Computer restarted today',
      yes: 'perf_2', no: 'fix_restart'),
  'perf_2': Node('Is there more than 10% free disk space?', 'Enough disk space',
      yes: 'perf_3', no: 'fix_disk'),
  'perf_3': Node('Open Task Manager (Ctrl + Shift + Esc) and close programs using a lot of memory.',
      'Heavy programs closed', yes: 'solved', no: 'escalate', isFix: true),
  'fix_restart': Node('Save your work and restart the computer.',
      'Computer restarted', yes: 'solved', no: 'escalate', isFix: true),
  'fix_disk': Node('Empty the Recycle Bin and delete files you no longer need.',
      'Disk space freed', yes: 'solved', no: 'escalate', isFix: true),
};

class Category {
  String name;
  IconData icon;
  Color color; // the color of the category tile
  String firstNode; // id of the first question of this category
  Category(this.name, this.icon, this.color, this.firstNode);
}

// the list of categories displayed on the first page
List<Category> categories = [
  Category('Network', Icons.wifi, const Color(0xFF3B82F6), 'net_1'),
  Category('Printer', Icons.print, const Color(0xFF0D9488), 'prn_1'),
  Category('Account', Icons.lock, const Color(0xFFD97706), 'acc_1'),
  Category('Performance', Icons.speed, const Color(0xFF7C3AED), 'perf_1'),
];
