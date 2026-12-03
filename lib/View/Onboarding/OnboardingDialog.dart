import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:deep_manage_app/Styles/Color.dart';

import 'package:deep_manage_app/Service/AppConfigService.dart';
import 'package:deep_manage_app/Service/AppSetup.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// One-time onboarding dialog shown after a user's first successful registration.
///
/// Presents two options:
///  1. Watch the training video (plays YouTube on a dedicated full-screen page).
///  2. Read the user guide (renders the bundled PDF inline).
///
/// The YouTube URL is fetched from the backend so it can be changed remotely.
class OnboardingDialog extends StatefulWidget {
  const OnboardingDialog({super.key});

  @override
  State<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<OnboardingDialog> {
  bool _loadingVideo = false;
  bool _loadingPdf = false;

  // -------------------------------------------------------------------------
  // Video — push a dedicated page so rotation and fullscreen work correctly
  // -------------------------------------------------------------------------

  Future<void> _openVideo() async {
    if (_loadingVideo) return;
    setState(() => _loadingVideo = true);

    String videoUrl;
    try {
      videoUrl = await AppConfigService.instance
          .getTrainingVideoUrl(baseUrl: AppSetup.baseUrl);
    } catch (_) {
      videoUrl = 'https://youtu.be/vL9MGKMpIX0';
    } finally {
      if (mounted) setState(() => _loadingVideo = false);
    }

    final videoId =
        YoutubePlayer.convertUrlToId(videoUrl) ?? 'vL9MGKMpIX0';

    if (!mounted) return;
    // Push full-screen page — dialog breaks on rotation
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _VideoPage(videoId: videoId),
      fullscreenDialog: true,
    ));
  }

  // -------------------------------------------------------------------------
  // PDF guide
  // -------------------------------------------------------------------------

  Future<void> _openGuide() async {
    if (_loadingPdf) return;
    setState(() => _loadingPdf = true);

    try {
      final byteData =
          await rootBundle.load('assets/guide/shopaide_guide.pdf');
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/shopaide_guide.pdf');
      await tempFile.writeAsBytes(
          byteData.buffer.asUint8List(), flush: true);

      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => _PdfDialog(pdfPath: tempFile.path),
      );
    } finally {
      if (mounted) setState(() => _loadingPdf = false);
    }
  }

  // -------------------------------------------------------------------------
  // Build — adapts layout for portrait vs landscape to prevent overflow
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final mq = MediaQuery.of(context);
    final isLandscape = mq.orientation == Orientation.landscape;

    // In landscape the viewport height is very small; use most of it and
    // keep content compact. In portrait use the comfortable default.
    final maxH = mq.size.height * (isLandscape ? 0.96 : 0.88);

    return Dialog(
      // Give the dialog more horizontal room in landscape so it doesn't clip
      insetPadding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 24 : 40,
        vertical: isLandscape ? 6 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            isLandscape ? 14 : 24,
            24,
            isLandscape ? 8 : 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App Logo at the top
              Center(
                child: Image.asset(
                  'assets/images/shopaide_logo.png',
                  height: isLandscape ? 42 : 64,
                  width: isLandscape ? 42 : 64,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: isLandscape ? 6 : 14),
              Text(
                l10n.onboardingWelcomeTitle,
                style: (isLandscape
                        ? theme.textTheme.titleMedium
                        : theme.textTheme.titleLarge)
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isLandscape ? 4 : 8),
              Text(
                l10n.onboardingSubtitle,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: color.textMuted),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isLandscape ? 10 : 20),
              _OptionTile(
                icon: Icons.play_circle_fill_rounded,
                color: color.danger,
                title: l10n.onboardingWatchVideo,
                subtitle: l10n.onboardingWatchVideoSub,
                loading: _loadingVideo,
                onTap: _openVideo,
                compact: isLandscape,
              ),
              SizedBox(height: isLandscape ? 8 : 12),
              _OptionTile(
                icon: Icons.picture_as_pdf_rounded,
                color: Colors.teal.shade600,
                title: l10n.onboardingReadGuide,
                subtitle: l10n.onboardingReadGuideSub,
                loading: _loadingPdf,
                onTap: _openGuide,
                compact: isLandscape,
              ),
              SizedBox(height: isLandscape ? 6 : 16),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.onboardingSkip,
                  style: TextStyle(
                      color: color.textMuted,
                      fontSize: isLandscape ? 12 : 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable option tile
// ---------------------------------------------------------------------------

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool loading;
  // compact = true collapses padding/icon for landscape mode
  final bool compact;

  const _OptionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.loading = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = compact ? 36.0 : 44.0;
    final double vPad = compact ? 10.0 : 14.0;

    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: vPad),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.4), width: 1.5),
          borderRadius: BorderRadius.circular(14),
          color: color.withOpacity(0.05),
        ),
        child: Row(
          children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: loading
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: color),
                    )
                  : Icon(icon, color: color, size: compact ? 20 : 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: compact ? 13 : 15)),
                  if (!compact) const SizedBox(height: 2),
                  if (!compact)
                    Text(subtitle,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ---------------------------------------------------------------------------
// YouTube training video player
// ---------------------------------------------------------------------------

class _VideoPage extends StatefulWidget {
  final String videoId;
  const _VideoPage({required this.videoId});

  @override
  State<_VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<_VideoPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    // Strictly lock orientation to portrait
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        enableCaption: false,
        isLive: false,
        forceHD: false,
        useHybridComposition: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  Future<void> _openInYouTube() async {
    final appUri = Uri.parse('vnd.youtube:${widget.videoId}');
    final webUri = Uri.parse('https://www.youtube.com/watch?v=${widget.videoId}');
    try {
      if (await canLaunchUrl(appUri)) {
        await launchUrl(appUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}
    if (await canLaunchUrl(webUri)) {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          l10n.onboardingVideoTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: YoutubePlayer(
                  controller: _controller,
                  showVideoProgressIndicator: true,
                  progressIndicatorColor: color.danger,
                  progressColors: const ProgressBarColors(
                    playedColor: color.danger,
                    handleColor: color.danger,
                  ),
                  bottomActions: [
                    const SizedBox(width: 14.0),
                    const CurrentPosition(),
                    const SizedBox(width: 8.0),
                    ProgressBar(
                      isExpanded: true,
                      colors: const ProgressBarColors(
                        playedColor: color.danger,
                        handleColor: color.danger,
                      ),
                    ),
                    const RemainingDuration(),
                    const PlaybackSpeedButton(),
                    // FullScreenButton omitted to remove the square rotation button
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _openInYouTube,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFCC0000), // Professional YouTube Red
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: const Color(0x66CC0000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
                  label: Text(
                    l10n.openInYouTube,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PDF viewer dialog
// ---------------------------------------------------------------------------

class _PdfDialog extends StatefulWidget {
  final String pdfPath;
  const _PdfDialog({required this.pdfPath});

  @override
  State<_PdfDialog> createState() => _PdfDialogState();
}

class _PdfDialogState extends State<_PdfDialog> {
  int _totalPages = 0;
  int _currentPage = 1;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).onboardingGuideTitle,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: PDFView(
                filePath: widget.pdfPath,
                enableSwipe: true,
                swipeHorizontal: false,
                autoSpacing: true,
                pageFling: true,
                fitEachPage: true,
                onRender: (pages) =>
                    setState(() => _totalPages = pages ?? 0),
                onPageChanged: (page, _) =>
                    setState(() => _currentPage = (page ?? 0) + 1),
              ),
            ),
            if (_totalPages > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  Localizations.localeOf(context).languageCode == 'bn'
                      ? 'পাতা $_currentPage / $_totalPages'
                      : 'Page $_currentPage / $_totalPages',
                  style: TextStyle(
                      color: color.textMuted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
