import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/services/support_service.dart';

class SupportInboxScreen extends StatelessWidget {
  const SupportInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supportService = SupportService.to;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Inbox'),
      ),
      body: StreamBuilder<List<SupportTicket>>(
        stream: supportService.getTickets(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.amber));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No support tickets.', style: TextStyle(color: Colors.grey)));
          }

          final tickets = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: ticket.status == 'Open' ? Colors.orange : Colors.green,
                    child: Icon(ticket.status == 'Open' ? Icons.error_outline : Icons.check, color: Colors.white, size: 20),
                  ),
                  title: Text(ticket.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${ticket.category} • ${DateFormat('dd MMM').format(ticket.createdAt)}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Message:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(ticket.message, style: const TextStyle(fontSize: 15)),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (ticket.status == 'Open')
                                ElevatedButton(
                                  onPressed: () => supportService.updateTicketStatus(ticket.id, 'Resolved'),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                  child: const Text('Mark as Resolved', style: TextStyle(color: Colors.white)),
                                )
                              else
                                TextButton(
                                  onPressed: () => supportService.updateTicketStatus(ticket.id, 'Open'),
                                  child: const Text('Reopen Ticket', style: TextStyle(color: Colors.orange)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
