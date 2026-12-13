import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';
import 'package:universal_glass_example/previews/form/afir_button.dart';

class HomeImageCard extends StatelessWidget {
  final String imageAsset;
  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback? onTap;

  const HomeImageCard({
    super.key,
    required this.imageAsset,
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
    this.actionLabel = 'Accéder',
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final GlassLayoutContext glass = context.glassLayout;
    final Color primary = glass.palette.primary;
    final Color foreground = glass.palette.surfaceSecondary;
    final BorderRadius cardRadius = BorderRadius.circular(glass.radius(24.0));

    return SizedBox(
      height: glass.size(300.0),
      width: double.infinity,
      child: GlassSurfaceContainer(
        role: GlassSurfaceRole.card,
        style: GlassStyle.transparentAqua,
        borderRadius: cardRadius,
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        backgroundOpacity: 0.0,
        disableShadow: true,
        liftOnHover: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildImage(glass: glass, primary: primary, foreground: foreground),
            _buildOverlay(radius: cardRadius),
            _buildContent(glass: glass, primary: primary, radius: cardRadius),
          ],
        ),
      ),
    );
  }

  Widget _buildImage({
    required GlassLayoutContext glass,
    required Color primary,
    required Color foreground,
  }) {
    return Image.asset(
      imageAsset,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
      errorBuilder: (context, error, stack) =>
          _buildFallback(glass: glass, primary: primary, foreground: foreground),
    );
  }

  Widget _buildOverlay({required BorderRadius radius}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.35, 0.68, 1.0],
          colors: [
            Color.fromRGBO(0, 0, 0, 0.04),
            Color.fromRGBO(0, 0, 0, 0.10),
            Color.fromRGBO(0, 0, 0, 0.46),
            Color.fromRGBO(0, 0, 0, 0.90),
          ],
        ),
      ),
    );
  }

  Widget _buildContent({
    required GlassLayoutContext glass,
    required Color primary,
    required BorderRadius radius,
  }) {
    return Padding(
      padding: EdgeInsets.all(glass.spacing(20.0)),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIcon(glass: glass, primary: primary),
            SizedBox(height: glass.spacing(10.0)),
            _buildEyebrow(glass),
            SizedBox(height: glass.spacing(5.0)),
            _buildTitle(glass),
            SizedBox(height: glass.spacing(6.0)),
            _buildDescription(glass),
            SizedBox(height: glass.spacing(14.0)),
            _buildAction(glass),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon({required GlassLayoutContext glass, required Color primary}) {
    return RepaintBoundary(
      child: GlassSurfaceContainer(
        width: glass.size(42.0),
        height: glass.size(42.0),
        borderRadius: BorderRadius.circular(glass.radius(13.0)),
        backgroundColor: primary.withValues(alpha: 0.22),
        backgroundOpacity: 1.0,
        disableBackdropEffects: true,
        disableShadow: false,
        liftOnHover: false,
        padding: EdgeInsets.zero,
        child: Icon(icon, color: Colors.white, size: glass.size(22.0)),
      ),
    );
  }

  Widget _buildEyebrow(GlassLayoutContext glass) {
    return Text(
      eyebrow,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.78),
        fontSize: glass.fontSize(11.0),
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
      ),
    );
  }

  Widget _buildTitle(GlassLayoutContext glass) {
    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white,
        fontSize: glass.fontSize(21.0),
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
    );
  }

  Widget _buildDescription(GlassLayoutContext glass) {
    return Text(
      description,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.82),
        fontSize: glass.fontSize(13.0),
        height: 1.30,
      ),
    );
  }

  Widget _buildAction(GlassLayoutContext glass) {
    return RepaintBoundary(
      child: AfirButton(
        label: actionLabel,
        leadingIcon: Icons.arrow_forward_rounded,
        width: glass.size(150.0),
        height: glass.size(40.0),
        onTap: onTap ?? () {},
        showTooltip: false,
        backgroundColor: const Color(0xFF3D403E),
      ),
    );
  }

  Widget _buildFallback({
    required GlassLayoutContext glass,
    required Color primary,
    required Color foreground,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withValues(alpha: 0.28),
            primary.withValues(alpha: 0.08),
            foreground.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Center(
        child: Icon(icon, size: glass.size(64.0), color: foreground.withValues(alpha: 0.20)),
      ),
    );
  }
}