import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class TrekkingGearScreen extends StatelessWidget {
  TrekkingGearScreen({super.key});

  final List<Map<String, String>> trekkingItems = [
    {
      "name": "Trekking Shoes",
      "image": "assets/trek2.jpg",
      "url": "https://www.amazon.in/Bacca-Bucci-7-Eye-Boots-Inspired/dp/B0BJ7JVSD7"
    },
    {
      "name": "Climbing Rope",
      "image": "assets/trek3.jpg",
      "url": "https://www.amazon.in/Motilal-Dulichand-Climbing-White-Miter/dp/B07HRTMQB8"
    },
    {
      "name": "Trekking Backpack",
      "image": "assets/trek4.jpg",
      "url": "https://www.amazon.in/MOUNTILE-Travel-Backpack-Water-Compartment/dp/B0CKVKY4LP"
    },
    {
      "name": "Trekking Poles Pair",
      "image": "assets/trek5.jpg",
      "url": "https://www.amazon.in/LAXEVIE-Aluminum-Collapsible-Hiking-Poles/dp/B0FQWKRDRY"
    },
     {
      "name": "Trekking Pant for mens",
      "image": "assets/trek6.jpg",
      "url": "https://www.amazon.in/CLAWEAR-Convertible-Zip-Off-Trekking-Resistant/dp/B0DRSKMMFJ/ref=sr_1_1_sspa?crid=2ZROV80U277AA&dib=eyJ2IjoiMSJ9.TdxT1uki5iEMf-7MddGCvahbdLSlKN9hSFs1esFLVh2Or_8WQKMDiOJB3uf2yhQGn4XhaTk1L7HYLLU9jkmh3EJrSZVZPQ6tWGttP09PfpN6Ph8BQHNQc99wGb_tLlOeF78jXhkr8gT9TRR2sjIUSyglQH-T4lyDQVfnKgAYwmtKQ09eNUrPX6aiBBlLTUFdYd44w1MR_a4JCxskZWnR32BG7EwiJlXTnXqONoNOyhyMRGNkIPIz7Upm7RvG2E4pmy5fKydkt0dUJJkAOFFJzwvzaELA9I-SlfjUaZDtKfk.bafaH1dJMgI8O-2WMDim4d44SgIYe1JLjtUDYHgNvEY&dib_tag=se&keywords=trekking+pants+for+man&qid=1762135092&sprefix=trekking%2Caps%2C193&sr=8-1-spons&sp_csd=d2lkZ2V0TmFtZT1zcF9hdGY&psc=1"
    },
    {
      "name": "Camping Tent",
      "image": "assets/trek7.jpg",
      "url": "https://www.amazon.in/NEWDRU-Waterproof-Protection-Lightweight-Adventures/dp/B0F6YR9GHG/ref=sr_1_1_sspa?crid=1CQTOI6BC8NZT&dib=eyJ2IjoiMSJ9.IZ0Sk32Afgsu1H73AKX4Ovp_rjAxZrdoL7FwErlbFRZdHdWVIrKA89tBWwPrN7bB42PEmf5nbYAovghyOfB4CjN6lQ5K-QNmLirEcbq3r19ECkEaNFwlecpfJ8M0uE2DT9uxf2sU7oTCgYtoGmCjmynTyUv6zUuQvOtf88oGGH-5bvwOfZhXlsfU5ne22rAneDwk0uACPkRRw8jYJLim-sPY8WPsT73y3X9YimucZJ8wnmrKeJN8HxgoDO0s7jnU80w9_LCMQEsdRtisabM4_IhAkO2TPwBDJw8kMBnjC8E.gOK6bnfPWFObtgMb9-XzEnpPDrCX4caP7_0CXTJc2Pk&dib_tag=se&keywords=trekking%2Btent&qid=1762135253&sprefix=trekking%2Btent%2Caps%2C192&sr=8-1-spons&sp_csd=d2lkZ2V0TmFtZT1zcF9hdGY&th=1"
    },
  ];

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0EC),
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: const Color(0xFFF87443),
        centerTitle: true,
        title: Text(
          "Trekking Gears",
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          itemCount: trekkingItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.7, // Equal card proportion
          ),
          itemBuilder: (context, index) {
            final item = trekkingItems[index];
            return Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              clipBehavior: Clip.antiAlias,
              child: Container(
                height: 270, // 🔥 Fixed total card height
                color: const Color.fromARGB(255, 241, 223, 223),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 🖼 Equal-sized image area
                    SizedBox(
                      height: 130,
                      child: Image.asset(
                        item["image"]!,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported, size: 40),
                      ),
                    ),
                    // 📋 Item details + button
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item["name"]!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: 34,
                              child: ElevatedButton(
                                onPressed: () => _launchUrl(item["url"]!),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF87443),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  "Buy Now",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
