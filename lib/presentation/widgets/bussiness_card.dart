import 'package:clientes_app/config/tools/human_formats.dart';
import 'package:clientes_app/domain/entities/bussiness_entity.dart';
import 'package:clientes_app/presentation/providers/shedule_days_map_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:map_launcher/map_launcher.dart';

class BussinessCard extends ConsumerWidget {
  final Bussiness buss;
  const BussinessCard({super.key, required this.buss});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    List<String> getDaysLabel(List<int> scheduleDays) {
      final dayConfig = ref.read(scheduleDaysMapProvider);
      final List<String> dayList = [];
      for (var day in scheduleDays) {
        final match = dayConfig.firstWhere((item) => item['value'] == day);
        final String label = match['label'];
        dayList.add(label);
      }
      return dayList;
    }

    String setDaysRange(List<int> scheduleDays) {
      final list = getDaysLabel(scheduleDays);
      if (list.isEmpty) return '';
      if (list.length == 1) return list.first;
      return '${list.first} - ${list.last}';
    }

    return Card(
      borderOnForeground: false,
      elevation: 2,
      shadowColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  height: 126,
                  width: 140,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(8),
                    border: BoxBorder.all(),
                  ),
                  padding: EdgeInsets.all(12),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 114),
                    child: Text(
                      textWidthBasis: TextWidthBasis.values[1],
                      buss.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -4,
                  right: -4,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () async {
                      await MapLauncher.directions(
                        .coords(
                          buss.compassGPS.coordinates[1],
                          buss.compassGPS.coordinates[0],
                        ),
                      ).show();
                    },
                    label: Text('Como llegar?'),
                    icon: Icon(Icons.fork_left_sharp, size: 20),
                  ),
                ),
              ],
            ),
            Spacer(),
            Column(
              children: [
                Text(buss.description),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      setDaysRange(buss.schedule.days),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    //*pasar por human formats
                    Text(
                      '${HumanFormats.timeHumanFormat(buss.schedule.startYourney)} - ${HumanFormats.timeHumanFormat(buss.schedule.endYourney)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text('busCardServices'.tr()),
                SizedBox(
                  height: 20,
                  width: size.width * 0.52,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: ScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: buss.products.length,
                    itemBuilder: (context, index) {
                      final product = buss.products[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(product.name),
                      );
                    },
                  ),
                ),
                Text(buss.address),
                Row(
                  children: [
                    Icon(
                      Icons.star_half_outlined,
                      color: Colors.yellow.shade800,
                    ),
                    Text(buss.starsRate.toString()),
                  ],
                ),
              ],
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }
}
