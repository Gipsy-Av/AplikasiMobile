import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Kartu untuk menampilkan FCM Token + tombol salin + Subscribe/Unsubscribe topic.
/// Token ini yang nanti ditempel di Postman.
class FcmTokenCard extends StatefulWidget {
  const FcmTokenCard({super.key});

  @override
  State<FcmTokenCard> createState() => _FcmTokenCardState();
}

class _FcmTokenCardState extends State<FcmTokenCard> {
  // Default true karena NotificationService.init() langsung subscribe ke 'kelas'
  bool _isSubscribedKelas = true;
  bool _isProcessingTopic = false;
  late final Future<String?> _tokenFuture =
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.getToken();

  Future<void> _setTopicSubscription(bool subscribe) async {
    setState(() => _isProcessingTopic = true);
    try {
      if (subscribe) {
        await FirebaseMessaging.instance.subscribeToTopic('kelas');
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic('kelas');
      }
      if (!mounted) return;
      setState(() => _isSubscribedKelas = subscribe);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            subscribe
                ? 'Berhasil subscribe ke topic "kelas"'
                : 'Berhasil unsubscribe dari topic "kelas"',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah topic: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessingTopic = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _tokenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }
        final token = snapshot.data ?? 'Token tidak tersedia';
        return Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FCM Token:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SelectableText(token, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin Token'),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: token));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Token disalin!')),
                    );
                  },
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Text(
                      'Topic "kelas": ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _isSubscribedKelas ? 'Subscribed' : 'Unsubscribed',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _isSubscribedKelas ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Subscribe'),
                      onPressed: _isProcessingTopic || _isSubscribedKelas
                          ? null
                          : () => _setTopicSubscription(true),
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.notifications_off),
                      label: const Text('Unsubscribe'),
                      onPressed: _isProcessingTopic || !_isSubscribedKelas
                          ? null
                          : () => _setTopicSubscription(false),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

