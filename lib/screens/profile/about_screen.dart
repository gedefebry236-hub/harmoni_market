import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color _primaryTeal = Color(0xFF0E6B64);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _backgroundGray = Color(0xFFF8FAFB);
  static const Color _surfaceWhite = Color(0xFFFFFFFF);
  static const Color _borderGray = Color(0xFFE5E7EB);
  static const Color _textPrimary = Color(0xFF111827);
  static const Color _textSecondary = Color(0xFF6B7280);

  static const List<_TeamMember> _members = [
    _TeamMember(nim: '2415051009', name: 'Gede Febri Andrian (Ketua)'),
    _TeamMember(nim: '2415051096', name: 'Made Pasek Merta Sujati'),
    _TeamMember(nim: '2415051035', name: 'Neza Aulia Safitri'),
    _TeamMember(nim: '2415051051', name: 'Juberta Kalvarisman Waruwu'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceWhite,
      appBar: AppBar(
        backgroundColor: _surfaceWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 92,
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: _primaryTeal,
            padding: const EdgeInsets.only(left: 12),
          ),
          child: const Text(
            'Kembali',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        titleSpacing: 4,
        title: const Text(
          'Tentang aplikasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: _borderGray),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _accentOrange,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: const Text(
                'HM',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Harmoni Market',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Versi 1.0.0 · Proyek UAS Pengembangan Aplikasi Mobile',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: _textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: _surfaceWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _borderGray),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      color: _backgroundGray,
                      border: Border(
                        bottom: BorderSide(color: _borderGray, width: 1),
                      ),
                    ),
                    child: const Text(
                      'Anggota kelompok',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                  ),
                  for (var i = 0; i < _members.length; i++) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: _borderGray,
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _members[i].name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: _textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _members[i].nim,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: _textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TeamMember {
  final String nim;
  final String name;

  const _TeamMember({
    required this.nim,
    required this.name,
  });
}
