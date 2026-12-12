import 'package:material_ui/material_ui.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

import 'journey.dart';
import 'river_map.dart';
import 'theme.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({
    super.key,
    required this.arabic,
    required this.onToggleLanguage,
    required this.onToggleTheme,
  });

  final bool arabic;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  JourneyStatus _status = JourneyStatus.onTheWay;

  @override
  Widget build(BuildContext context) {
    final journey = Journey(_status, arabic: widget.arabic);
    final wide = MediaQuery.sizeOf(context).width >= 840;

    Widget header({required bool fill}) => _Header(
      journey: journey,
      fill: fill,
      onToggleLanguage: widget.onToggleLanguage,
      onToggleTheme: widget.onToggleTheme,
    );

    return Scaffold(
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: header(fill: true)),
                Expanded(
                  flex: 6,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(40),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: _Routes(journey: journey),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header(fill: false),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: _Routes(journey: journey),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _StatusPicker(
        arabic: widget.arabic,
        selected: _status,
        onSelected: (status) => setState(() => _status = status),
      ),
    );
  }
}

/// The answer to "where is it?", on a field colored by the journey's status.
class _Header extends StatelessWidget {
  const _Header({
    required this.journey,
    required this.fill,
    required this.onToggleLanguage,
    required this.onToggleTheme,
  });

  final Journey journey;

  /// Whether to stretch over the height of the window.
  final bool fill;

  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final field = fieldColor(journey.status);
    final onField = onFieldColor(journey.status);
    final dark = Theme.of(context).brightness == Brightness.dark;

    final map = RiverMap(
      cities: journey.cities,
      progress: journey.progress,
      color: onField,
      parcelColor: field,
    );

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      color: field,
      child: SafeArea(
        bottom: false,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: onField),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              fill ? 40 : 24,
              fill ? 28 : 12,
              fill ? 28 : 12,
              fill ? 40 : 28,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        journey.parcel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onToggleLanguage,
                      style: TextButton.styleFrom(foregroundColor: onField),
                      child: Text(journey.arabic ? 'English' : 'العربية'),
                    ),
                    IconButton(
                      onPressed: onToggleTheme,
                      color: onField,
                      tooltip: switch ((journey.arabic, dark)) {
                        (false, false) => 'Use dark theme',
                        (false, true) => 'Use light theme',
                        (true, false) => 'المظهر الداكن',
                        (true, true) => 'المظهر الفاتح',
                      },
                      icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (fill)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      // Keeps the river's proportions in a tall window.
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AspectRatio(aspectRatio: 1.7, child: map),
                      ),
                    ),
                  )
                else
                  SizedBox(height: 190, child: map),
                const SizedBox(height: 20),
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          journey.headline,
                          style: TextStyle(
                            fontSize: fill ? 44 : 32,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            letterSpacing: journey.arabic ? 0 : -0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Text(
                            journey.detail,
                            style: const TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The two routes: this parcel's, stop by stop, and a smaller one sideways.
class _Routes extends StatelessWidget {
  const _Routes({required this.journey});

  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color route(JourneyStatus status) => routeColor(status, scheme.brightness);

    final upcoming = LocationStateStyle(
      color: scheme.outline,
      textStyle: TextStyle(color: scheme.onSurfaceVariant),
      dashed: true,
    );
    final travelled = LocationStateStyle(
      color: route(
        journey.status == JourneyStatus.delivered
            ? JourneyStatus.delivered
            : JourneyStatus.onTheWay,
      ),
    );
    LocationStateStyle attention(JourneyStatus status) => LocationStateStyle(
      color: route(status),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
      glow: true,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle.merge(
          style: const TextStyle(fontSize: 16, height: 1.4),
          child: DeliveryPath(
            // Start over when the status changes, so the right stop is open.
            key: ValueKey(journey.status),
            locations: journey.stops,
            markerGap: 16,
            descriptionStyle: const TextStyle(fontSize: 14, height: 1.5),
            stateStyles: {
              LocationState.completed: travelled,
              LocationState.current: attention(JourneyStatus.onTheWay),
              LocationState.delayed: attention(JourneyStatus.delayed),
              LocationState.failed: attention(JourneyStatus.failed),
              LocationState.pending: upcoming,
            },
            trailingBuilder: (context, stop) => Text(
              journey.timeAt(stop.id),
              style: TextStyle(
                fontSize: 14,
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(
          journey.otherParcel,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: DeliveryPath(
            locations: journey.otherStops,
            axis: Axis.horizontal,
            horizontalExtent: 85,
            iconSize: 18,
            markerGap: 8,
            stateStyles: {
              LocationState.completed: LocationStateStyle(
                color: route(JourneyStatus.onTheWay),
              ),
              LocationState.current: LocationStateStyle(
                color: route(JourneyStatus.onTheWay),
                textStyle: const TextStyle(fontWeight: FontWeight.w600),
              ),
              LocationState.pending: upcoming,
            },
          ),
        ),
      ],
    );
  }
}

/// Switches the example between situations.
class _StatusPicker extends StatelessWidget {
  const _StatusPicker({
    required this.arabic,
    required this.selected,
    required this.onSelected,
  });

  final bool arabic;
  final JourneyStatus selected;
  final ValueChanged<JourneyStatus> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(
            spacing: 8,
            children: [
              for (final status in JourneyStatus.values)
                ChoiceChip(
                  label: Text(Journey(status, arabic: arabic).statusName),
                  selected: status == selected,
                  showCheckmark: false,
                  selectedColor: fieldColor(status),
                  labelStyle: TextStyle(
                    fontFamily: 'Alexandria',
                    color: status == selected
                        ? onFieldColor(status)
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  onSelected: (_) => onSelected(status),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
