import 'package:clientes_app/domain/entities/service_rate.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ServiceRateScreen extends StatefulWidget {
  final ServiceRate arguments;
  const ServiceRateScreen({super.key, required this.arguments});

  @override
  State<ServiceRateScreen> createState() => _ServiceRateScreenState();
}

class _ServiceRateScreenState extends State<ServiceRateScreen> {
  bool isFavorite = false;
  final TextEditingController _controller = TextEditingController();

  void submitBusinessOpinition(int rate, String comment, bool isFavorite) {
    //todo metodo envio serviceRate
  }
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    int serviceRate = 0;

    void onRateChange(int rate) {
      serviceRate = rate;
    }

    const boxHeigth = 24.0;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => context.go('/'),
                  icon: Icon(Icons.arrow_back_ios),
                ),
              ],
            ),
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Container(
                height: 126,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: BoxBorder.all(),
                ),
                padding: EdgeInsets.all(12),
                child: Center(
                  child: Text(
                    widget.arguments.bussName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 34),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: size.width * 0.8),
              child: Text(
                'rateTitle'.tr(),
                style: TextStyle(fontWeight: FontWeight.w400, fontSize: 21),
              ),
            ),
            SizedBox(height: boxHeigth),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: size.width * 0.8),
              child: Text(
                plural('rateSubTitle', 1, args: [widget.arguments.serviceName]),
                style: TextStyle(fontWeight: FontWeight.w300, fontSize: 18),
              ),
            ),
            const SizedBox(height: boxHeigth),
            RatingSelector(onRatingChanged: onRateChange),
            const SizedBox(height: 40),
            Text('rateTellMore'.tr()),
            const SizedBox(height: boxHeigth),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(),
                minLines: 3,
                maxLines: 6,
                keyboardType: TextInputType.numberWithOptions(),
              ),
            ),
            const SizedBox(height: boxHeigth),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('rateAddToFav'.tr()),
                Checkbox(
                  value: isFavorite,
                  onChanged: (bool? value) {
                    setState(() {
                      isFavorite = value!;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            submitBusinessOpinition(serviceRate, _controller.text, isFavorite),
        label: Text('submit'.tr()),
      ),
    );
  }
}

class RatingSelector extends StatefulWidget {
  final int initialRating;
  final ValueChanged<int> onRatingChanged;
  const RatingSelector({
    super.key,
    this.initialRating = 0,
    required this.onRatingChanged,
  });

  @override
  State<StatefulWidget> createState() => _RatingSelectorState();
}

class _RatingSelectorState extends State<RatingSelector> {
  late int _currentRating;

  final Map<int, String> _ratingLabels = {
    1: 'rateList01'.tr(),
    2: 'rateList02'.tr(),
    3: 'rateList03'.tr(),
    4: 'rateList04'.tr(),
    5: 'rateList05'.tr(),
  };

  @override
  void initState() {
    super.initState();
    _currentRating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, ((index) {
            final starIndex = index + 1;
            final isSelected = starIndex <= _currentRating;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _currentRating = starIndex;
                });
                widget.onRatingChanged(_currentRating);
              },
              child: Padding(
                padding: EdgeInsetsGeometry.symmetric(horizontal: 6.0),
                child: AnimatedScale(
                  scale: isSelected ? 1.15 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutBack,
                  child: Icon(
                    isSelected
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 48,
                    color: Colors.amber,
                  ),
                ),
              ),
            );
          })),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            _currentRating > 0
                ? _ratingLabels[_currentRating]!
                : 'tapToRate'.tr(),
            key: ValueKey<int>(_currentRating),
            style: TextStyle(
              fontSize: 16,
              fontWeight: _currentRating > 0
                  ? FontWeight.w600
                  : FontWeight.normal,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}
