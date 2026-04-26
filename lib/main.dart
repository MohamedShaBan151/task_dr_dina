import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modular Inverse Task ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0B0F1A),
        fontFamily: 'monospace',
      ),
      home: const ModularInversePage(),
    );
  }
}

// ── Colors ──────────────────────────────────────────────
const kBg       = Color(0xFF0B0F1A);
const kSurface  = Color(0xFF111827);
const kBorder   = Color(0xFF1F2D45);
const kAccent   = Color(0xFFF0B429);   // gold
const kBlue     = Color(0xFF3B82F6);
const kText     = Color(0xFFE2E8F0);
const kMuted    = Color(0xFF4A6080);
const kError    = Color(0xFFFF4757);

// ── Extended GCD ─────────────────────────────────────────
class GcdResult {
  final int gcd;
  final int coeff;
  final List<Map<String, int>> steps;
  GcdResult(this.gcd, this.coeff, this.steps);
}

GcdResult extendedGCD(int a, int b) {
  final steps = <Map<String, int>>[];
  int oldR = a, r = b;
  int oldX = 1, x = 0;

  while (r != 0) {
    final q = oldR ~/ r;
    steps.add({'old_r': oldR, 'r': r, 'q': q, 'rem': oldR - q * r});
    final tmpR = r;
    r = oldR - q * r;
    oldR = tmpR;
    final tmpX = x;
    x = oldX - q * x;
    oldX = tmpX;
  }
  return GcdResult(oldR, oldX, steps);
}

// ── Main Page ─────────────────────────────────────────────
class ModularInversePage extends StatefulWidget {
  const ModularInversePage({super.key});
  @override
  State<ModularInversePage> createState() => _ModularInversePageState();
}

class _ModularInversePageState extends State<ModularInversePage>
    with SingleTickerProviderStateMixin {

  final _aCtrl = TextEditingController();
  final _mCtrl = TextEditingController();

  int?    _inverse;
  int?    _gcd;
  String? _error;
  bool    _hasResult  = false;
  bool    _showSteps  = false;
  List<Map<String, int>> _steps = [];

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _aCtrl.dispose();
    _mCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    final a = int.tryParse(_aCtrl.text.trim());
    final m = int.tryParse(_mCtrl.text.trim());

    setState(() {
      _hasResult = false;
      _showSteps = false;
      _error     = null;
      _inverse   = null;
    });

    if (a == null || m == null || m <= 1) {
      setState(() {
        _error     = 'Please enter valid numbers\n(m must be > 1)';
        _hasResult = true;
      });
      _animCtrl.forward(from: 0);
      return;
    }

    final result = extendedGCD(a, m);

    if (result.gcd != 1) {
      setState(() {
        _gcd       = result.gcd;
        _error     = 'No inverse exists!\ngcd($a, $m) = ${result.gcd} ≠ 1';
        _hasResult = true;
        _steps     = result.steps;
      });
    } else {
      final inv = ((result.coeff % m) + m) % m;
      setState(() {
        _inverse   = inv;
        _gcd       = 1;
        _hasResult = true;
        _steps     = result.steps;
      });
    }
    _animCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final a = int.tryParse(_aCtrl.text.trim());
    final m = int.tryParse(_mCtrl.text.trim());

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 28),
              _buildCard(a, m),
              if (_hasResult) ...[
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: _error != null
                        ? _buildErrorCard()
                        : _buildResultCard(a, m),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: kAccent.withOpacity(0.08),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: kAccent.withOpacity(0.3)),
          ),
          child: const Text(
            '🔐  CRYPTOGRAPHY TOOL',
            style: TextStyle(
              color: kAccent,
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 14),
        RichText(
          textAlign: TextAlign.center,
          text: const TextSpan(
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: kText,
            ),
            children: [
              TextSpan(text: 'Modular '),
              TextSpan(text: 'Inverse ', style: TextStyle(color: kAccent)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Extended Euclidean Algorithm',
          style: TextStyle(color: kMuted, fontSize: 12, letterSpacing: 0.5),
        ),
        const Text(
          'Task for Dr.Dina',
          style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: kAccent,
            ),
        ),
      ],
    );
  }

  // ── Main Card ───────────────────────────────────────────
  Widget _buildCard(int? a, int? m) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          // Gold top line
          Container(
            height: 2,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              gradient: LinearGradient(colors: [
                Colors.transparent,
                kAccent,
                Colors.transparent,
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Formula
                _buildFormulaBox(),
                const SizedBox(height: 20),
                // Inputs row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildInput(_aCtrl, 'a', 'e.g. 27')),
                    Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: Container(
                        width: 48,
                        alignment: Alignment.center,
                        child: const Text(
                          'mod',
                          style: TextStyle(
                            color: kBlue,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: _buildInput(_mCtrl, 'm', 'e.g. 392')),
                  ],
                ),
                const SizedBox(height: 20),
                // Button
                GestureDetector(
                  onTap: _calculate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: kAccent,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: kAccent.withOpacity(0.25),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('⚡ ', style: TextStyle(fontSize: 16)),
                        Text(
                          'Calculate Inverse',
                          style: TextStyle(
                            color: Color(0xFF0B0F1A),
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0F18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      child: RichText(
        text: const TextSpan(
          style: TextStyle(fontSize: 13, letterSpacing: 0.3),
          children: [
            TextSpan(text: 'a', style: TextStyle(color: kAccent, fontWeight: FontWeight.w700)),
            TextSpan(text: ' × ', style: TextStyle(color: kMuted)),
            TextSpan(text: 'x', style: TextStyle(color: kAccent, fontWeight: FontWeight.w700)),
            TextSpan(text: ' ≡ 1 (mod ', style: TextStyle(color: kMuted)),
            TextSpan(text: 'm', style: TextStyle(color: kAccent, fontWeight: FontWeight.w700)),
            TextSpan(text: ')   →  find x', style: TextStyle(color: kMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 11, letterSpacing: 1.2, color: kMuted),
            children: [
              const TextSpan(text: 'VALUE '),
              TextSpan(
                  text: label.toUpperCase(),
                  style: const TextStyle(color: kAccent, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'-?\d*'))],
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: kText,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF2D3D55), fontSize: 14),
            filled: true,
            fillColor: const Color(0xFF0D0F18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: kAccent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          ),
        ),
      ],
    );
  }

  // ── Result Card ─────────────────────────────────────────
  Widget _buildResultCard(int? a, int? m) {
    final inv = _inverse!;
    final verify = a != null && m != null ? (a * inv) % m : null;

    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 2,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              gradient: LinearGradient(colors: [
                Colors.transparent, kAccent, Colors.transparent
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_aCtrl.text}⁻¹ mod ${_mCtrl.text} =',
                  style: const TextStyle(
                    color: kMuted, fontSize: 12, letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$inv',
                  style: const TextStyle(
                    color: kAccent,
                    fontSize: 54,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D0F18),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: kBorder),
                  ),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 12, color: kMuted),
                      children: [
                        const TextSpan(text: 'Verify: '),
                        TextSpan(
                            text: '${_aCtrl.text}',
                            style: const TextStyle(color: kBlue, fontWeight: FontWeight.w700)),
                        const TextSpan(text: ' × '),
                        TextSpan(
                            text: '$inv',
                            style: const TextStyle(color: kBlue, fontWeight: FontWeight.w700)),
                        if (a != null)
                          TextSpan(text: ' = ${a * inv} = '),
                        if (verify != null)
                          TextSpan(
                              text: '$verify',
                              style: const TextStyle(
                                  color: kAccent, fontWeight: FontWeight.w700)),
                        TextSpan(
                            text: ' (mod ${_mCtrl.text}) ✓',
                            style: const TextStyle(color: kMuted)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Steps toggle
                GestureDetector(
                  onTap: () => setState(() => _showSteps = !_showSteps),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: _showSteps ? kAccent : kBorder),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _showSteps ? '▼  Hide Steps' : '▶  Show Steps',
                          style: TextStyle(
                            color: _showSteps ? kAccent : kMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_showSteps) ...[
                  const SizedBox(height: 12),
                  _buildSteps(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSteps() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF080D14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'EUCLIDEAN STEPS',
            style: TextStyle(color: kMuted, fontSize: 10, letterSpacing: 1.5),
          ),
          const SizedBox(height: 10),
          ..._steps.asMap().entries.map((e) {
            final i = e.key + 1;
            final s = e.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 12, color: kMuted),
                  children: [
                    TextSpan(
                        text: '$i.  ',
                        style: const TextStyle(
                            color: kBlue, fontWeight: FontWeight.w700)),
                    TextSpan(text: '${s['old_r']} = ${s['q']} × ${s['r']} + '),
                    TextSpan(
                        text: '${s['rem']}',
                        style: const TextStyle(
                            color: kAccent, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            );
          }),
          const Divider(color: kBorder, height: 20),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: kMuted),
              children: [
                const TextSpan(
                    text: '→  ',
                    style: TextStyle(color: kBlue, fontWeight: FontWeight.w700)),
                const TextSpan(text: 'gcd = 1  ·  inverse = '),
                TextSpan(
                    text: '${_inverse}',
                    style: const TextStyle(
                        color: kAccent, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kError.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ERROR',
            style: TextStyle(color: kMuted, fontSize: 11, letterSpacing: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(
              color: kError, fontSize: 15, fontWeight: FontWeight.w700, height: 1.5,
            ),
          ),
          if (_steps.isNotEmpty) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => setState(() => _showSteps = !_showSteps),
              child: Text(
                _showSteps ? '▼ Hide Steps' : '▶ Show Steps anyway',
                style: const TextStyle(color: kMuted, fontSize: 12),
              ),
            ),
            if (_showSteps) ...[const SizedBox(height: 10), _buildSteps()],
          ],
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return const Text(
      'Code Modular Multiplicative Inverse\nExtended Euclidean Algorithm',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFF1F2D45), fontSize: 11, height: 1.6),
    );
  }
}