import 'package:material_ui/material_ui.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const KawtarTV());
}

class KawtarTV extends StatelessWidget {
  const KawtarTV({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kawtar TV',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090713),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB026FF),
          brightness: Brightness.dark,
        ),
      ),

      routes: {
        '/': (context) => const AuthPage(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  static const Color purple = Color(0xFF9D4EDD);
  static const Color pink = Color(0xFFFF3CAC);
  static const Color gold = Color(0xFFFFD166);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isLogin ? 'Bienvenue sur Kawtar_TV !' : 'Compte créé !'),
          backgroundColor: purple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  InputDecoration _inputDecoration({required String label, required IconData icon, Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white60),
      prefixIcon: Icon(icon, color: purple),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFF171326),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 19),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: purple, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool obscure = false,
    Widget? suffix
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      cursorColor: pink,
      decoration: _inputDecoration(label: label, icon: icon, suffix: suffix),
      validator: validator,
    );
  }

  Widget _buildPasswordField() {
    return _buildTextField(
      controller: _passwordController,
      label: 'Mot de passe',
      icon: Icons.lock_outline_rounded,
      obscure: _obscurePassword,
      suffix: IconButton(
        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white54),
      ),
      validator: (value) => (value == null || value.isEmpty) ? 'Entrez votre mot de passe' : (value.length < 6 ? 'Minimum 6 caractères' : null),
    );
  }
  Widget _buildConfirmPasswordField() {
    return _buildTextField(
      controller: _confirmPasswordController,
      label: 'Confirmer le mot de passe',
      icon: Icons.verified_user_outlined,
      obscure: _obscureConfirm,
      suffix: IconButton(
        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
        icon: Icon(_obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.white54),
      ),
      validator: (value) => (value == null || value.isEmpty) ? 'Confirmez votre mot de passe' : (value != _passwordController.text ? 'Les mots de passe ne correspondent pas' : null),
    );
  }
  Widget _buildGradientButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(colors: [purple, pink]),
        boxShadow: [BoxShadow(color: pink.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 7))],
      ),
      child: ElevatedButton(
        onPressed: _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isLogin ? 'SE CONNECTER' : 'CRÉER MON COMPTE', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
            const SizedBox(width: 12),
            const Icon(Icons.arrow_forward_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(top: -100, right: -100, child: Container(width: 260, height: 260, decoration: BoxDecoration(shape: BoxShape.circle, color: purple.withOpacity(0.12)))),
          Positioned(bottom: -120, left: -100, child: Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, color: pink.withOpacity(0.09)))),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                bool isDesktop = constraints.maxWidth > 800;
                return Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 25, vertical: 30),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isDesktop ? 450 : 430),
                      child: Column(
                        children: [
                          SizedBox(height: isDesktop ? 60 : 20),
                          Container(
                            padding: const EdgeInsets.all(23),
                            decoration: BoxDecoration(
                              color: const Color(0xFF100D1D),
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(color: purple.withOpacity(0.25)),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 12))], // Ombre.
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_isLogin ? 'Welcome Back!' : 'Join Kawtar_TV!', style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  // Sous-titre:
                                  Text(_isLogin ? 'Connectez-vous pour découvrir vos films préférés.' : 'Créez votre compte et profitez du divertissement.', style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
                                  const SizedBox(height: 28),
                                  if (!_isLogin) ...[_buildTextField(controller: _nameController, label: 'Nom complet', icon: Icons.person_outline_rounded, validator: (v) => (v == null || v.trim().isEmpty) ? 'Entrez votre nom' : null), const SizedBox(height: 17)],

                                  _buildTextField(controller: _emailController, label: 'Adresse Email', icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) => (v == null || v.isEmpty) ? 'Entrez votre email' : (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v) ? 'Email invalide' : null)),
                                  const SizedBox(height: 17),

                                  _buildPasswordField(),
                                  if (!_isLogin) ...[const SizedBox(height: 17), _buildConfirmPasswordField()],
                                  if (_isLogin) Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: const Text('Mot de passe oublié ?', style: TextStyle(color: pink, fontSize: 12)))),
                                  const SizedBox(height: 18),
                                  _buildGradientButton(),
                                  const SizedBox(height: 23),

                                  // Ligne "OU" (Separator):
                                  Row(children: [Expanded(child: Divider(color: Colors.white.withOpacity(0.12))), const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OU', style: TextStyle(color: Colors.white38, fontSize: 11))), Expanded(child: Divider(color: Colors.white.withOpacity(0.12)))]),
                                  const SizedBox(height: 18),

                                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                    Flexible(child: Text(_isLogin ? "Pas encore de compte ?" : "Déjà un compte ?", style: const TextStyle(color: Colors.white60, fontSize: 12))),
                                    TextButton(
                                      onPressed: () => setState(() { _isLogin = !_isLogin; _formKey.currentState?.reset(); }),
                                      child: Text(_isLogin ? "S'inscrire" : "Se connecter", style: const TextStyle(color: pink, fontWeight: FontWeight.bold)),
                                    )
                                  ]),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text('© 2026 KAWTAR_TV • ALL RIGHTS RESERVED', textAlign: TextAlign.center, style: TextStyle(color: Colors.white30, fontSize: 9, letterSpacing: 1.5)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}