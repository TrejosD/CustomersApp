import 'package:clientes_app/domain/entities/availability_entity.dart';
import 'package:clientes_app/domain/entities/bussiness_entity.dart';
import 'package:clientes_app/domain/entities/product.dart';
import 'package:clientes_app/domain/entities/space_time_entity.dart';
import 'package:clientes_app/features/notifications/notification_service.dart';
import 'package:clientes_app/infrastructure/repositories/appointment_repository_impl.dart';
import 'package:clientes_app/infrastructure/repositories/availability_repository_impl.dart';
import 'package:clientes_app/presentation/widgets/show_alert_error.dart';
import 'package:clientes_app/presentation/widgets/show_success_dialog.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SetAppointmentDialog extends ConsumerStatefulWidget {
  final List<Product> productList;
  final Bussiness bussiness;
  final String bussinessID;
  final String userID;
  final Availability ava;
  final SpaceTimeEntity avaSlots;
  final AppointmentRepositoryImpl appointmentRepo;
  final AvailabilityRepositoryImpl availabilityRepo;
  const SetAppointmentDialog({
    super.key,
    required this.productList,
    required this.bussiness,
    required this.userID,
    required this.ava,
    required this.avaSlots,
    required this.bussinessID,
    required this.appointmentRepo,
    required this.availabilityRepo,
  });

  @override
  ConsumerState<SetAppointmentDialog> createState() =>
      _SetAppointmentDialogState();
}

class _SetAppointmentDialogState extends ConsumerState<SetAppointmentDialog> {
  bool error = false;
  String productID = '';
  @override
  Widget build(BuildContext context) {
    final NotificationService notification = NotificationService();
    final colorSchema = Theme.of(context).colorScheme;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'sentAppointmentRequest'.tr(),
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'selectService'.tr(),
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            SizedBox(height: 12),
            DropdownButtonFormField<String>(
              hint: Text('serviceHint'.tr()),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.grey,
              ),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC), // Fondo sutil para el campo
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.blueAccent,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                productID = value ?? '';
                error = false;
                setState(() {});
              },
              items: widget.productList.map((product) {
                return DropdownMenuItem(
                  value: product.id,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.all(4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(product.name, style: TextStyle(fontSize: 15)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            error
                ? Text(
                    'mustSelectAService'.tr(),
                    style: TextStyle(color: Colors.red),
                  )
                : SizedBox(),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: Text('cancel'.tr()),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorSchema.inversePrimary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (productID.isEmpty || productID.trim().isEmpty) {
                      error = true;
                      setState(() {});
                      return;
                    }
                    try {
                      final app = await widget.appointmentRepo.setAppointment(
                        widget.ava.id!,
                        widget.bussinessID,
                        widget.userID,
                        productID,
                        widget.ava.dayDate!,
                        widget.avaSlots.startTime,
                        widget.avaSlots.id,
                      );
                      //todo necesito que drodown menu me entregue algo mas completo, como {id: '', name: ''}
                      notification.setNotificationRateBusiness(
                        app.first.id,
                        widget.bussinessID,
                        widget.bussiness.name,
                        'service',
                        widget.avaSlots.startTime,
                      );
                      if (mounted) {
                        Navigator.of(context).pop();
                        showDialog(
                          context: context,
                          builder: (context) => ShowSuccessDialog(
                            message: 'appointmentRequestSucceed'.tr(),
                          ),
                        );
                      }
                    } on DioException catch (e) {
                      String dbMessage = '';
                      if (e.response != null) {
                        if (e.response!.statusCode == 400) {
                          dbMessage = 'appointmentWindowNotAvailable'.tr();
                        }
                        if (e.response!.statusCode == 404) {
                          dbMessage = 'notEnoughtTimeForAppointment'.tr();
                        }
                        if (e.response!.statusCode == 409) {
                          dbMessage = 'appointmentSpaceAlreadyTaken'.tr();
                        }
                      }
                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => ShowAlertError(
                            title: 'takenSpaceTitle'.tr(),
                            message: dbMessage,
                            buss: widget.bussiness,
                          ),
                        );
                        // mostrarmos alerta, espacio no disponible
                      } else {
                        if (mounted) {
                          showDialog(
                            context: context,
                            builder: (context) => ShowAlertError(
                              title: 'networkErrorTitle'.tr(),
                              message: 'tryAgainLater'.tr(),
                              buss: widget.bussiness,
                            ),
                          );
                        }
                      }
                    } catch (e, stacktrace) {
                      print('No fue DioException');
                      print(e);
                      print(stacktrace);
                      if (mounted) {
                        showDialog(
                          context: context,
                          builder: (context) => ShowAlertError(
                            title: 'errorTitle'.tr(),
                            message: 'unexpectedErrorMessage'.tr(),
                            buss: widget.bussiness,
                          ),
                        );
                      }
                    }
                  },
                  child: Text('accept').tr(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
