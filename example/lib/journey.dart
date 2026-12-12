import 'package:hugeicons/hugeicons.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

/// The situations the example can show.
enum JourneyStatus { onTheWay, delayed, failed, delivered }

/// A parcel travelling down the Tigris from Baghdad to a home in Basra.
///
/// Every text is written in both languages side by side, to keep the example
/// short. A real app would use generated localizations.
class Journey {
  const Journey(this.status, {required this.arabic});

  final JourneyStatus status;
  final bool arabic;

  String _t(String english, String inArabic) => arabic ? inArabic : english;

  String get parcel => _t('Parcel 4821', 'الطرد 4821');

  String get statusName => switch (status) {
    JourneyStatus.onTheWay => _t('On the way', 'في الطريق'),
    JourneyStatus.delayed => _t('Delayed', 'متأخر'),
    JourneyStatus.failed => _t('Missed', 'لم يُسلَّم'),
    JourneyStatus.delivered => _t('Delivered', 'تم التسليم'),
  };

  String get headline => switch (status) {
    JourneyStatus.onTheWay => _t('With you by 18:40', 'يصلك قبل الساعة 18:40'),
    JourneyStatus.delayed => _t('Now due at 21:15', 'الموعد الجديد 21:15'),
    JourneyStatus.failed => _t('Missed you at 18:42', 'لم نجدك الساعة 18:42'),
    JourneyStatus.delivered => _t(
      'Delivered at 18:32',
      'وصل الطرد الساعة 18:32',
    ),
  };

  String get detail => switch (status) {
    JourneyStatus.onTheWay => _t(
      'Your parcel is in Amarah, one depot from your door.',
      'الطرد الآن في العمارة، ويفصله عن بابك مستودع واحد.',
    ),
    JourneyStatus.delayed => _t(
      'A road closure south of Amarah added about two and a half hours.',
      'إغلاق طريق جنوب العمارة أخّر الطرد نحو ساعتين ونصف.',
    ),
    JourneyStatus.failed => _t(
      'Nobody answered the door. The courier tries again tomorrow after 16:00.',
      'لم يفتح أحد الباب. سيعود المندوب غداً بعد الساعة 16:00.',
    ),
    JourneyStatus.delivered => _t(
      'Handed over at your front door.',
      'سُلّم الطرد عند باب منزلك.',
    ),
  };

  List<String> get cities => arabic
      ? const ['بغداد', 'الكوت', 'العمارة', 'البصرة']
      : const ['Baghdad', 'Kut', 'Amarah', 'Basra'];

  bool get _pastAmarah =>
      status == JourneyStatus.failed || status == JourneyStatus.delivered;

  /// How far the parcel is, counted in [cities].
  double get progress => _pastAmarah ? 3 : 2;

  List<Location> get stops => [
    Location(
      id: 'baghdad',
      name: _t('Baghdad depot', 'مستودع بغداد'),
      description: _t(
        'Collected from the sender and sorted.',
        'استُلم الطرد من المرسل وفُرز.',
      ),
      state: LocationState.completed,
      icon: HugeIcons.strokeRoundedWarehouse,
      markerRadius: _depot,
    ),
    Location(
      id: 'kut',
      name: _t('Kut', 'الكوت'),
      state: LocationState.completed,
      markerRadius: _depot,
    ),
    Location(
      id: 'amarah',
      name: _t('Amarah', 'العمارة'),
      description: switch (status) {
        JourneyStatus.onTheWay => _t(
          'Changing vans. Leaves for Basra at 14:00.',
          'يُنقل إلى مركبة أخرى ويغادر إلى البصرة الساعة 14:00.',
        ),
        JourneyStatus.delayed => _t(
          'Waiting for the road to Basra to reopen.',
          'ينتظر إعادة فتح الطريق إلى البصرة.',
        ),
        _ => null,
      },
      state: switch (status) {
        JourneyStatus.onTheWay => LocationState.current,
        JourneyStatus.delayed => LocationState.delayed,
        _ => LocationState.completed,
      },
      initiallyExpanded: true,
      markerRadius: _depot,
    ),
    Location(
      id: 'basra',
      name: _t('Basra depot', 'مستودع البصرة'),
      state: _pastAmarah ? LocationState.completed : LocationState.pending,
      icon: HugeIcons.strokeRoundedWarehouse,
      markerRadius: _depot,
    ),
    Location(
      id: 'home',
      name: _t('Your home', 'منزلك'),
      description: switch (status) {
        JourneyStatus.failed => _t(
          'The parcel is safe at the Basra depot until tomorrow.',
          'الطرد محفوظ في مستودع البصرة حتى الغد.',
        ),
        JourneyStatus.delivered => null,
        _ => _t(
          'The courier calls ten minutes before arriving.',
          'يتصل بك المندوب قبل وصوله بعشر دقائق.',
        ),
      },
      state: switch (status) {
        JourneyStatus.failed => LocationState.failed,
        JourneyStatus.delivered => LocationState.completed,
        _ => LocationState.pending,
      },
      initiallyExpanded: status == JourneyStatus.failed,
      icon: HugeIcons.strokeRoundedHome01,
      markerRadius: _home,
    ),
  ];

  /// When the parcel reached, or should reach, the stop with this [id].
  String timeAt(Object? id) => switch (id) {
    'baghdad' => '08:10',
    'kut' => '10:45',
    'amarah' => '13:20',
    'basra' => status == JourneyStatus.delayed ? '19:25' : '16:50',
    _ => switch (status) {
      JourneyStatus.onTheWay => '18:40',
      JourneyStatus.delayed => '21:15',
      JourneyStatus.failed => '18:42',
      JourneyStatus.delivered => '18:32',
    },
  };

  String get otherParcel =>
      _t('Also coming: books from Erbil', 'في الطريق أيضاً: كتب من أربيل');

  List<Location> get otherStops => [
    Location(
      name: _t('Erbil', 'أربيل'),
      state: LocationState.completed,
      markerRadius: _depot,
    ),
    Location(
      name: _t('Kirkuk', 'كركوك'),
      state: LocationState.current,
      markerRadius: _depot,
    ),
    Location(
      name: _t('Baghdad', 'بغداد'),
      state: LocationState.pending,
      markerRadius: _depot,
    ),
    Location(
      name: _t('Your home', 'منزلك'),
      state: LocationState.pending,
      icon: HugeIcons.strokeRoundedHome01,
      markerRadius: _home,
    ),
  ];

  // Depots are square, the customer's home is round.
  static const double _depot = 8;
  static const double _home = 99;
}
