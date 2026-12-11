import 'package:clientes_app/config/tools/human_formats.dart';
import 'package:clientes_app/domain/entities/space_time_entity.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AppointmentTile extends StatelessWidget {
  final SpaceTimeEntity sloth;
  const AppointmentTile({super.key, required this.sloth});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(),
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Column(
        children: [
          Text(
            HumanFormats.timeHumanFormat(sloth.startTime.toString()),
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4),
          Container(
            constraints: BoxConstraints(maxHeight: 110, maxWidth: 238),
            decoration: BoxDecoration(
              color: sloth.isAvailable
                  ? Colors.grey.shade50
                  : Colors.redAccent.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              sloth.isAvailable
                  ? 'clickToSetAppointment'.tr()
                  : 'notAvailable'.tr(),
              style: TextStyle(fontSize: 18),
            ),
          ),
          Divider(),
        ],
      ),
    );
  }
}
