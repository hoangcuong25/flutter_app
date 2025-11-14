import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  @override _LoginScreenState createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    if (auth.user != null) {
      // already logged in -> go to hikes
      Future.microtask(() => Navigator.pushReplacementNamed(context, '/hikes'));
    }
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: _userCtrl,
              decoration: InputDecoration(labelText: 'Username'),
              validator: (v) => (v==null || v.trim().isEmpty) ? 'Required' : null,
            ),
            TextFormField(
              controller: _passCtrl,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) => (v==null || v.isEmpty) ? 'Required' : null,
            ),
            SizedBox(height: 16),
            _loading ? CircularProgressIndicator() : ElevatedButton(
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                setState(() => _loading = true);
                final err = await auth.login(_userCtrl.text.trim(), _passCtrl.text);
                setState(() => _loading = false);
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                } else {
                  Navigator.pushReplacementNamed(context, '/hikes');
                }
              },
              child: Text('Login'),
            ),
            TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/signup'),
                child: Text('No account? Sign up')
            )
          ]),
        ),
      ),
    );
  }
}
