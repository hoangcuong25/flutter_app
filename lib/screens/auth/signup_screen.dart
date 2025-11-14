import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}
class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen:false);
    return Scaffold(
      appBar: AppBar(title: Text('Signup')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              controller: _usernameCtrl,
              decoration: InputDecoration(labelText: 'Username'),
              validator: (v) => (v==null || v.trim().isEmpty) ? 'Required' : null,
            ),
            TextFormField(
              controller: _passwordCtrl,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) => (v!=null && v.length>=6) ? null : 'Min 6 chars',
            ),
            TextFormField(
              controller: _confirmCtrl,
              decoration: InputDecoration(labelText: 'Confirm Password'),
              obscureText: true,
              validator: (v) => v==_passwordCtrl.text ? null : 'Passwords don\'t match',
            ),
            SizedBox(height: 16),
            _loading ? CircularProgressIndicator() : ElevatedButton(
              child: Text('Sign up'),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) return;
                setState(() => _loading = true);
                final err = await auth.signup(_usernameCtrl.text.trim(), _passwordCtrl.text);
                setState(() => _loading = false);
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Signup successful')));
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
            TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                child: Text('Already have account? Login')
            )
          ]),
        ),
      ),
    );
  }
}
