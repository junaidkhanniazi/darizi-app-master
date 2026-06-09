import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class SubscriptionRequestShimmer extends StatelessWidget {
  const SubscriptionRequestShimmer({super.key});

  Widget shimmerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Avatar
            Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 12),

            /// Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Container(
                    height: 14,
                    width: 150,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 8),

                  Container(
                    height: 12,
                    width: double.infinity,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 8),

                  Container(
                    height: 12,
                    width: 200,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 12),

                  /// Buttons placeholder
                  Row(
                    children: [
                      Container(
                        height: 30,
                        width: 70,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Container(
                        height: 30,
                        width: 70,
                        color: Colors.white,
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return shimmerCard();
      },
    );
  }
}