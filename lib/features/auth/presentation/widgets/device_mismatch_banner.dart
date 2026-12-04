import 'package:flutter/material.dart';

class DeviceMismatchBanner extends StatelessWidget {
  const DeviceMismatchBanner({
    super.key,
    required this.title,
    required this.message,
    required this.steps,
    this.deviceId,
  });

  final String title;
  final String message;
  final List<String> steps;
  final String? deviceId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFDA4AF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.phonelink_lock_rounded, color: Color(0xFFBE123C)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF9F1239),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: Color(0xFF881337), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFFECDD3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How to resolve:',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Color(0xFF881337),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  steps.join('\n'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
                if (deviceId != null && deviceId!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Current Phone ID: $deviceId',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color(0xFF334155),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
