import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/study_room.dart';
import '../../core/services/study_together_service.dart';
import '../../core/services/academic_service.dart';
import '../../core/theme/app_typography.dart';
import 'study_room_lobby_screen.dart';
import 'active_study_session_screen.dart';

class StudyTogetherEntryScreen extends StatefulWidget {
  final StudyTogetherService studyService;
  final AcademicService academicService;
  final ValueChanged<int>? onNavigateTab;

  const StudyTogetherEntryScreen({
    super.key,
    required this.studyService,
    required this.academicService,
    this.onNavigateTab,
  });

  @override
  State<StudyTogetherEntryScreen> createState() => _StudyTogetherEntryScreenState();
}

enum _DeskPassMode { join, host }

class _StudyTogetherEntryScreenState extends State<StudyTogetherEntryScreen> {
  // Design Tokens (Strict 1:1 with Stitch HTML)
  static const Color _paper = Color(0xFFFFF8F6);
  static const Color _card = Color(0xFFFFF1EC);
  static const Color _stationery = Color(0xFFFAF7F2);
  static const Color _ink = Color(0xFF211A17);
  static const Color _forest = Color(0xFF163C24);
  static const Color _forestHover = Color(0xFF1E4F30);
  static const Color _library = Color(0xFF3A497A);
  static const Color _libraryHover = Color(0xFF2E3B63);
  static const Color _rust = Color(0xFF994703);
  static const Color _mint = Color(0xFFC2EDCA);
  static const Color _mintDark = Color(0xFF1E5229);

  static const BoxShadow _ledgeShadow = BoxShadow(
    color: _ink,
    offset: Offset(0, 4),
    blurRadius: 0,
  );

  static const BoxShadow _smallLedgeShadow = BoxShadow(
    color: _ink,
    offset: Offset(0, 2.5),
    blurRadius: 0,
  );

  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _titleController = TextEditingController(text: 'Finals Prep');
  String _selectedCourse = 'General Study';
  _DeskPassMode _deskPassMode = _DeskPassMode.join;
  int _selectedDeskCount = 6;
  bool _isJoining = false;
  bool _isCreating = false;
  String? _dismissedRoomId;

  @override
  void initState() {
    super.initState();
    final courses = widget.academicService.activeCourses;
    if (courses.isNotEmpty) {
      _selectedCourse = courses.first.code;
      _titleController.text = '${courses.first.code} Finals Prep';
    }
    widget.studyService.addListener(_onStudyServiceUpdated);
  }

  @override
  void didUpdateWidget(covariant StudyTogetherEntryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studyService != widget.studyService) {
      oldWidget.studyService.removeListener(_onStudyServiceUpdated);
      widget.studyService.addListener(_onStudyServiceUpdated);
    }
  }

  void _onStudyServiceUpdated() {
    if (!mounted) return;
    final currentRoom = widget.studyService.activeRoom;
    if (currentRoom != null && currentRoom.id != _dismissedRoomId) {
      // New room became active, clear any prior dismiss state
      _dismissedRoomId = null;
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.studyService.removeListener(_onStudyServiceUpdated);
    _codeController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  void _openActiveRoom() {
    final room = widget.studyService.activeRoom;
    if (room == null) return;

    if (room.status == StudyRoomStatus.active ||
        room.status == StudyRoomStatus.breakMode ||
        room.status == StudyRoomStatus.groupBreakRequested) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ActiveStudySessionScreen(
            studyService: widget.studyService,
            academicService: widget.academicService,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StudyRoomLobbyScreen(
            studyService: widget.studyService,
            academicService: widget.academicService,
          ),
        ),
      );
    }
  }

  Future<void> _handleJoin() async {
    final rawText = _codeController.text.trim();
    if (rawText.isEmpty || _isJoining) return;

    // Normalize "123 - 456 - 789" or "123456789" into "123-456-789"
    final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    String formattedCode = rawText.replaceAll(' ', '');
    if (digitsOnly.length == 9) {
      formattedCode =
          '${digitsOnly.substring(0, 3)}-${digitsOnly.substring(3, 6)}-${digitsOnly.substring(6, 9)}';
    }

    setState(() => _isJoining = true);
    final success = await widget.studyService.joinRoom(formattedCode);
    if (!mounted) return;
    setState(() => _isJoining = false);

    if (success) {
      _dismissedRoomId = null;
      _openActiveRoom();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "That study room doesn't exist or has already ended.",
            style: AppTypography.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _paper,
            ),
          ),
          backgroundColor: _rust,
        ),
      );
    }
  }

  Future<void> _handleCreateRoom() async {
    if (_isCreating) return;
    final activeRoom = widget.studyService.activeRoom;
    final isHost = activeRoom != null &&
        activeRoom.hostId == widget.academicService.profile.id &&
        activeRoom.status != StudyRoomStatus.ended;

    if (isHost && _dismissedRoomId != activeRoom.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You already have an active study table. Jump back in or dismiss it first.',
            style: AppTypography.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _paper,
            ),
          ),
          backgroundColor: _rust,
        ),
      );
      return;
    }

    final roomTitle = _titleController.text.trim().isEmpty
        ? 'Finals Prep'
        : _titleController.text.trim();

    setState(() => _isCreating = true);
    await widget.studyService.createRoom(
      title: roomTitle,
      courseCode: _selectedCourse,
    );
    if (!mounted) return;
    setState(() {
      _isCreating = false;
      _dismissedRoomId = null;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudyRoomLobbyScreen(
          studyService: widget.studyService,
          academicService: widget.academicService,
        ),
      ),
    );
  }

  void _handleDismissActiveBanner() {
    final activeRoom = widget.studyService.activeRoom;
    if (activeRoom != null) {
      setState(() {
        _dismissedRoomId = activeRoom.id;
      });
      widget.studyService.leaveRoom();
    }
  }

  String _extractInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'ST';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final activeRoom = widget.studyService.activeRoom;
    final hasActiveRoom = activeRoom != null &&
        activeRoom.status != StudyRoomStatus.ended &&
        _dismissedRoomId != activeRoom.id;

    return Scaffold(
      backgroundColor: _paper,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Header Strip
                  _buildHeaderStrip(),
                  const SizedBox(height: 14),

                  // 2. 2x Boost Event Banner
                  _buildBoostEventBanner(),
                  const SizedBox(height: 16),

                  // 3. Active Study Tables (Live Desk Preview or Invite Banner)
                  if (hasActiveRoom)
                    _buildActiveRoomBanner(activeRoom)
                  else
                    _buildEmptyRoomInviteBanner(),
                  const SizedBox(height: 16),

                  // 4. Unified "Desk Pass" Container (Join or Create Table)
                  _buildDeskPassContainer(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Header Strip
  // ---------------------------------------------------------------------------
  Widget _buildHeaderStrip() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Together!',
            style: AppTypography.literata(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: -0.5,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: Text(
              'Study and Have Fun With Your Friends!',
              textAlign: TextAlign.center,
              style: AppTypography.literata(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontStyle: FontStyle.italic,
                color: _rust,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. 2x Boost Event Banner
  // ---------------------------------------------------------------------------
  Widget _buildBoostEventBanner() {
    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ink, width: 2.0),
        boxShadow: const [_ledgeShadow],
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Right-side vector sketch mascot/alarm clock graphic
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.80,
                  child: Transform.rotate(
                    angle: 8 * 3.1415926535 / 180,
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: CustomPaint(
                        painter: _AlarmClockMascotPainter(
                          inkColor: Color(0xA6211A17),
                          highlightColor: _card,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Main Text Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Countdown Centered Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ENDS IN:',
                      style: AppTypography.courierPrime(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _ink.withValues(alpha: 0.60),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '24 : 00 : 00',
                      style: AppTypography.courierPrime(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '2x BOOST!',
                  style: AppTypography.literata(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _rust,
                    letterSpacing: -0.3,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'XP  Doubled for limited Time!',
                  style: AppTypography.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _ink.withValues(alpha: 0.70),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3A. Active Room Banner (Live Desk Preview)
  // ---------------------------------------------------------------------------
  Widget _buildActiveRoomBanner(StudyRoom room) {
    final maxMembers = _selectedDeskCount;
    final members = room.participants;
    final memberCount = members.length;
    final chairsLeft = (maxMembers - memberCount).clamp(0, maxMembers);

    const avatarPalette = <Color>[
      _ink,
      _library,
      _rust,
      _forest,
      Color(0xFF5C4033),
      Color(0xFF2E3B63),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ink, width: 2.0),
        boxShadow: const [_ledgeShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room Tag Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _mint,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _ink, width: 1.0),
                  ),
                  child: Text(
                    '${room.id} Active Session Queue ($memberCount/$maxMembers)',
                    style: AppTypography.courierPrime(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _mintDark,
                      letterSpacing: 0.4,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Room Name
          Text(
            room.title,
            style: AppTypography.literata(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ink,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),

          // Desk Seats & Crown Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: _stationery,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _ink.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: List.generate(maxMembers, (index) {
                      if (index < members.length) {
                        final member = members[index];
                        final isHost = member.userId == room.hostId || member.isHost;
                        final bgColor = avatarPalette[index % avatarPalette.length];
                        final initials = _extractInitials(member.displayName);

                        return Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: bgColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: _ink, width: 1.2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                initials,
                                style: AppTypography.courierPrime(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: _paper,
                                  height: 1.0,
                                ),
                              ),
                            ),
                            if (isHost)
                              const Positioned(
                                top: -10,
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CustomPaint(
                                    painter: _HostCrownPainter(),
                                  ),
                                ),
                              ),
                          ],
                        );
                      } else {
                        // Empty dashed seat circle
                        return const CustomPaint(
                          painter: _DashedSeatCirclePainter(
                            color: Color(0x66211A17),
                          ),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                          ),
                        );
                      }
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$chairsLeft Chairs Left',
                  style: AppTypography.courierPrime(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _forest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // CTA Button: Jump Back To The Lobby Queue
          _TactileLedgeButton(
            label: 'Jump Back To The Lobby Queue',
            backgroundColor: _forest,
            hoverColor: _forestHover,
            textColor: _paper,
            onPressed: _openActiveRoom,
          ),
          const SizedBox(height: 8),

          // Dismiss Button
          _TactileDismissButton(
            label: 'Dismiss',
            onPressed: _handleDismissActiveBanner,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3B. Invite Banner (When No Room is Active)
  // ---------------------------------------------------------------------------
  Widget _buildEmptyRoomInviteBanner() {
    final maxMembers = _selectedDeskCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ink, width: 2.0),
        boxShadow: const [_ledgeShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tag Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _mint,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _ink, width: 1.0),
            ),
            child: Text(
              'OPEN STUDY TABLE (0/$maxMembers)',
              style: AppTypography.courierPrime(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _mintDark,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(height: 10),

          Text(
            'Start a Study Table With Friends',
            style: AppTypography.literata(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _ink,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Grab a seat, share your room pass code, and study side-by-side.',
            style: AppTypography.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: _ink.withValues(alpha: 0.70),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),

          // Empty Seats Preview Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: _stationery,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _ink.withValues(alpha: 0.20),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 6,
                  children: List.generate(maxMembers, (_) {
                    return const CustomPaint(
                      painter: _DashedSeatCirclePainter(
                        color: Color(0x66211A17),
                      ),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                      ),
                    );
                  }),
                ),
                Text(
                  '$maxMembers Chairs Left',
                  style: AppTypography.courierPrime(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: _forest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Unified "Desk Pass" Container (Join or Create Table)
  // ---------------------------------------------------------------------------
  Widget _buildDeskPassContainer() {
    final isJoinMode = _deskPassMode == _DeskPassMode.join;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ink, width: 2.0),
        boxShadow: const [_ledgeShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Segmented Top Toggle Pill: [ Enter Room Code ] | [ Open New Room ]
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _stationery,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _ink, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildModeTabButton(
                    label: '[ Enter Room Code ]',
                    isSelected: isJoinMode,
                    onTap: () => setState(() => _deskPassMode = _DeskPassMode.join),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildModeTabButton(
                    label: '[ Open New Room ]',
                    isSelected: !isJoinMode,
                    onTap: () => setState(() => _deskPassMode = _DeskPassMode.host),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (isJoinMode) _buildJoinRoomForm() else _buildCreateRoomForm(),
        ],
      ),
    );
  }

  Widget _buildModeTabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: isSelected ? _ink : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.courierPrime(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isSelected ? _paper : _ink.withValues(alpha: 0.70),
          ),
        ),
      ),
    );
  }

  Widget _buildJoinRoomForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ROOM CODE',
          style: AppTypography.courierPrime(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _ink,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: _stationery,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _ink, width: 2.0),
          ),
          child: TextField(
            controller: _codeController,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _handleJoin(),
            textAlign: TextAlign.center,
            inputFormatters: [
              _RoomCodeInputFormatter(),
            ],
            style: AppTypography.courierPrime(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _ink,
              letterSpacing: 2.2,
            ),
            decoration: InputDecoration(
              hintText: '000 - 000 - 000',
              hintStyle: AppTypography.courierPrime(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _ink.withValues(alpha: 0.35),
                letterSpacing: 2.2,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 14),
        _TactileLedgeButton(
          label: _isJoining ? 'Entering Room...' : 'Enter Room',
          backgroundColor: _library,
          hoverColor: _libraryHover,
          textColor: _stationery,
          onPressed: _isJoining ? null : _handleJoin,
        ),
      ],
    );
  }

  Widget _buildCreateRoomForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ROOM NAME',
          style: AppTypography.courierPrime(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _ink,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: _stationery,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _ink, width: 2.0),
          ),
          child: TextField(
            controller: _titleController,
            style: AppTypography.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _ink,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. Finals Prep',
              hintStyle: AppTypography.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _ink.withValues(alpha: 0.40),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Desk Count Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DESK COUNT',
              style: AppTypography.courierPrime(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _ink,
                letterSpacing: 0.6,
              ),
            ),
            Text(
              'TABLE CAPACITY',
              style: AppTypography.courierPrime(
                fontSize: 9,
                fontWeight: FontWeight.w400,
                color: _ink.withValues(alpha: 0.60),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Desk Count Selector Chips: [ 4 Desks ] | [ 6 Desks ]
        Row(
          children: [
            Expanded(
              child: _buildDeskCountChip(count: 4),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildDeskCountChip(count: 6),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Create Room Button
        _TactileLedgeButton(
          label: _isCreating ? 'Creating Room...' : 'Create Room',
          backgroundColor: _forest,
          hoverColor: _forestHover,
          textColor: _paper,
          onPressed: _isCreating ? null : _handleCreateRoom,
        ),
      ],
    );
  }

  Widget _buildDeskCountChip({required int count}) {
    final isSelected = _selectedDeskCount == count;

    return _TactileScaleWrapper(
      onTap: () => setState(() => _selectedDeskCount = count),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? _ink : _stationery,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _ink, width: 2.0),
          boxShadow: isSelected ? const [_smallLedgeShadow] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: isSelected ? _mint : _ink.withValues(alpha: 0.40),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '[ $count Desks ]',
              style: AppTypography.courierPrime(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? _paper : _ink.withValues(alpha: 0.70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Tactile Buttons & Input Formatters
// =============================================================================

class _TactileLedgeButton extends StatefulWidget {
  final String label;
  final Color backgroundColor;
  final Color hoverColor;
  final Color textColor;
  final VoidCallback? onPressed;

  const _TactileLedgeButton({
    required this.label,
    required this.backgroundColor,
    required this.hoverColor,
    required this.textColor,
    this.onPressed,
  });

  @override
  State<_TactileLedgeButton> createState() => _TactileLedgeButtonState();
}

class _TactileLedgeButtonState extends State<_TactileLedgeButton> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled
            ? (_) {
                setState(() => _isPressed = false);
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
        child: AnimatedScale(
          scale: _isPressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            transform: Matrix4.translationValues(0, _isPressed ? 2.0 : 0.0, 0),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
            decoration: BoxDecoration(
              color: _isHovered ? widget.hoverColor : widget.backgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF211A17), width: 2.0),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF211A17),
                  offset: Offset(0, _isPressed ? 1.5 : 4.0),
                  blurRadius: 0,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              textAlign: TextAlign.center,
              style: AppTypography.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: widget.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TactileDismissButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _TactileDismissButton({
    required this.label,
    required this.onPressed,
  });

  @override
  State<_TactileDismissButton> createState() => _TactileDismissButtonState();
}

class _TactileDismissButtonState extends State<_TactileDismissButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFF211A17).withValues(alpha: 0.30),
              width: 1.0,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: AppTypography.courierPrime(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF211A17).withValues(alpha: 0.75),
            ),
          ),
        ),
      ),
    );
  }
}

class _TactileScaleWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  const _TactileScaleWrapper({
    required this.child,
    required this.onTap,
  });

  @override
  State<_TactileScaleWrapper> createState() => _TactileScaleWrapperState();
}

class _TactileScaleWrapperState extends State<_TactileScaleWrapper> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: widget.child,
      ),
    );
  }
}

/// Formats room code input cleanly as `000 - 000 - 000` while typing.
class _RoomCodeInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final clamped = digits.length > 9 ? digits.substring(0, 9) : digits;

    final buffer = StringBuffer();
    for (int i = 0; i < clamped.length; i++) {
      if (i == 3 || i == 6) {
        buffer.write(' - ');
      }
      buffer.write(clamped[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// =============================================================================
// Custom Painters (1:1 Vector Port from Stitch HTML)
// =============================================================================

/// Golden Crown SVG icon positioned above the Host's seat avatar.
class _HostCrownPainter extends CustomPainter {
  const _HostCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;
    canvas.save();
    canvas.scale(sx, sy);

    const ink = Color(0xFF211A17);
    const goldFill = Color(0xFFF59E0B);
    const goldDark = Color(0xFFD97706);
    const gemFill = Color(0xFFFEF08A);

    final crownPath = Path()
      ..moveTo(3, 17.5)
      ..lineTo(4.5, 7.5)
      ..lineTo(8.5, 12)
      ..lineTo(12, 5.5)
      ..lineTo(15.5, 12)
      ..lineTo(19.5, 7.5)
      ..lineTo(21, 17.5)
      ..close();

    final fillPaint = Paint()
      ..color = goldFill
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(crownPath, fillPaint);
    canvas.drawPath(crownPath, strokePaint);

    // Base band rect
    final bandRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 17, 18, 2.5),
      const Radius.circular(0.75),
    );
    canvas.drawRRect(bandRect, Paint()..color = goldDark);
    canvas.drawRRect(
      bandRect,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Three crown tip pearls
    final gemFillPaint = Paint()..color = gemFill;
    final gemStrokePaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (final center in const [Offset(4.5, 7.0), Offset(12.0, 5.0), Offset(19.5, 7.0)]) {
      canvas.drawCircle(center, 1.25, gemFillPaint);
      canvas.drawCircle(center, 1.25, gemStrokePaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Dashed circular seat placeholder for empty desks.
class _DashedSeatCirclePainter extends CustomPainter {
  final Color color;

  const _DashedSeatCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final rect = Offset.zero & size;
    final path = Path()..addOval(rect.deflate(1.0));

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      const double dashLength = 3.2;
      const double gapLength = 2.6;
      while (distance < metric.length) {
        final double next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedSeatCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Right-side vector sketch alarm clock mascot ported from HTML SVG (`viewBox="0 0 72 64"`).
class _AlarmClockMascotPainter extends CustomPainter {
  final Color inkColor;
  final Color highlightColor;

  const _AlarmClockMascotPainter({
    required this.inkColor,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 72.0;
    final sy = size.height / 64.0;
    canvas.save();
    canvas.scale(sx, sy);

    Paint stroke(double width, [double opacity = 1.0]) => Paint()
      ..color = inkColor.withValues(alpha: inkColor.a * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Outer & inner clock body ellipses
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(36, 35), width: 54, height: 42),
      stroke(2.2),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(36, 35), width: 51, height: 39),
      stroke(1.0, 0.35),
    );

    // Top alarm button arc
    final topCap = Path()
      ..moveTo(31, 7)
      ..cubicTo(31, 5.2, 33, 3.5, 36, 3.5)
      ..cubicTo(39, 3.5, 41, 5.2, 41, 7);
    canvas.drawPath(topCap, stroke(2.0));

    // Ringing vibration lines (left & right)
    final rightWave1 = Path()
      ..moveTo(59, 13)
      ..cubicTo(61.5, 15, 63, 17.5, 63, 20);
    final rightWave2 = Path()
      ..moveTo(64, 16.5)
      ..cubicTo(66.5, 19, 68, 22, 68, 25.5);
    final leftWave1 = Path()
      ..moveTo(13, 13)
      ..cubicTo(10.5, 15, 9, 17.5, 9, 20);
    final leftWave2 = Path()
      ..moveTo(8, 16.5)
      ..cubicTo(5.5, 19, 4, 22, 4, 25.5);

    for (final wave in [rightWave1, rightWave2, leftWave1, leftWave2]) {
      canvas.drawPath(wave, stroke(1.5, 0.75));
    }

    // Bottom legs
    canvas.drawLine(const Offset(17, 51), const Offset(12, 57), stroke(2.5));
    canvas.drawLine(const Offset(55, 51), const Offset(60, 57), stroke(2.5));

    // Happy eyebrows
    final leftBrow = Path()
      ..moveTo(20, 28)
      ..cubicTo(20.5, 25, 24, 24, 27.5, 27);
    final rightBrow = Path()
      ..moveTo(44.5, 27)
      ..cubicTo(48, 24, 51.5, 25, 52, 28);
    canvas.drawPath(leftBrow, stroke(1.6));
    canvas.drawPath(rightBrow, stroke(1.6));

    // Eyes
    final eyePaint = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(24, 32), width: 4.0, height: 4.6),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(48, 32), width: 4.0, height: 4.6),
      eyePaint,
    );

    // Eye highlights
    final glintPaint = Paint()
      ..color = highlightColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(23.3, 31.2), 0.7, glintPaint);
    canvas.drawCircle(const Offset(47.3, 31.2), 0.7, glintPaint);

    // Rosy cheeks
    canvas.drawLine(const Offset(16, 35.5), const Offset(19, 35.5), stroke(1.3, 0.5));
    canvas.drawLine(const Offset(53, 35.5), const Offset(56, 35.5), stroke(1.3, 0.5));

    // Smile
    final smile = Path()
      ..moveTo(26, 36)
      ..cubicTo(29, 42, 43, 42, 46, 36);
    canvas.drawPath(smile, stroke(2.0));

    final underSmile = Path()
      ..moveTo(31, 39.5)
      ..cubicTo(33, 41.5, 39, 41.5, 41, 39.5);
    canvas.drawPath(underSmile, stroke(1.2, 0.5));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AlarmClockMascotPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}
