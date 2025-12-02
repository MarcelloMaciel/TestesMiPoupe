// IMPORTANTE: Adicione as dependências do Firebase E de Localização no pubspec.yaml:
//
// dependencies:
//   flutter:
//     sdk: flutter
//   flutter_localizations: # <--- OBRIGATÓRIO PARA O CALENDÁRIO FUNCIONAR
//     sdk: flutter
//   firebase_core: ^2.24.2
//   firebase_auth: ^4.16.0
//   cloud_firestore: ^4.14.0
//   intl: ^0.18.1
//   fl_chart: ^0.68.0
//   collection: ^1.17.2
//
// GARANTA que no seu pubspec.yaml tenha:
// flutter:
//   uses-material-design: true

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:collection/collection.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- Paleta de Cores ---
const Color lightGray = Color(0xFFEBE8E9);
const Color primaryGreen = Color(0xFF1BDE45);
const Color secondaryBlue = Color(0xFF013794);
const Color darkBlue = Color(0xFF001656);
const Color cardBlue = Color(0xFF003399); 
const Color almostBlack = Color(0xFF030302);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  
  try {
    await Firebase.initializeApp();
    runApp(const MiPoupeApp());
  } catch (e) {
    print("Erro crítico ao inicializar Firebase: $e");
    runApp(ErrorApp(message: "Erro na inicialização: $e"));
  }
}

class ErrorApp extends StatelessWidget {
  final String message;
  const ErrorApp({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: Text(message, textAlign: TextAlign.center)),
      ),
    );
  }
}

class MiPoupeApp extends StatefulWidget {
  const MiPoupeApp({super.key});

  @override
  State<MiPoupeApp> createState() => _MiPoupeAppState();
}

class _MiPoupeAppState extends State<MiPoupeApp> {
  ThemeMode _themeMode = ThemeMode.light;
  // CORREÇÃO: A stream é inicializada apenas uma vez para evitar recarregamento da tela
  late final Stream<User?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = FirebaseAuth.instance.authStateChanges();
  }

  void _toggleTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  static final ThemeData lightTheme = ThemeData(
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: lightGray,
    brightness: Brightness.light,
    fontFamily: 'Roboto',
    cardColor: Colors.white,
    // REMOVIDO: A linha iconTheme com fontFamily causava erro. Removida.
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: almostBlack),
      bodyMedium: TextStyle(color: almostBlack),
      bodySmall: TextStyle(color: Colors.grey),
    ),
    dividerColor: Colors.grey[300],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(color: almostBlack),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: const BorderSide(color: secondaryBlue, width: 2.0)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: secondaryBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? secondaryBlue : Colors.grey.shade400),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? secondaryBlue.withOpacity(0.5) : Colors.grey.shade300),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: almostBlack,
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    // REMOVIDO: A linha iconTheme com fontFamily causava erro. Removida.
    appBarTheme: const AppBarTheme(
      backgroundColor: almostBlack,
      foregroundColor: lightGray,
      iconTheme: IconThemeData(color: lightGray),
    ),
    cardColor: darkBlue,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: lightGray),
      bodyMedium: TextStyle(color: lightGray),
      bodySmall: TextStyle(color: Colors.grey),
    ),
    dividerColor: Colors.grey[700],
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkBlue,
      labelStyle: const TextStyle(color: lightGray),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: const BorderSide(color: primaryGreen, width: 2.0)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: almostBlack,
        backgroundColor: primaryGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? primaryGreen : Colors.grey.shade400),
      trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? primaryGreen.withOpacity(0.5) : Colors.grey.shade700),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiPoupe',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _themeMode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'), 
      ],
      home: StreamBuilder<User?>(
        stream: _authStream, 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasData) {
            return HomeScreen(
              user: snapshot.data!,
              toggleTheme: _toggleTheme,
              initialThemeMode: _themeMode,
            );
          }
          return LoginScreen(toggleTheme: _toggleTheme, currentThemeMode: _themeMode);
        },
      ),
    );
  }
}

// --- Modelos de Dados ---
class Account {
  final String id;
  final String name;
  final String type;
  final double balance;
  final int iconCodePoint;
  final String? iconFontFamily;
  final int colorValue;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.iconCodePoint,
    this.iconFontFamily,
    required this.colorValue,
  });

  IconData get icon => IconData(
    iconCodePoint, 
    fontFamily: (iconFontFamily == null || iconFontFamily!.isEmpty) ? 'MaterialIcons' : iconFontFamily
  );
  
  Color get color => Color(colorValue);

  factory Account.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Account(
      id: doc.id,
      name: data['name'] ?? '',
      type: data['type'] ?? 'checking',
      balance: (data['balance'] ?? 0.0).toDouble(),
      iconCodePoint: data['iconCodePoint'] ?? Icons.attach_money.codePoint,
      iconFontFamily: data['iconFontFamily'] ?? 'MaterialIcons',
      colorValue: data['colorValue'] ?? Colors.blue.value,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'balance': balance,
      'iconCodePoint': iconCodePoint,
      'iconFontFamily': iconFontFamily ?? 'MaterialIcons',
      'colorValue': colorValue,
    };
  }
}

class Transaction {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final String category;
  final String accountId;
  final String type;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
    required this.accountId,
    required this.type,
  });

  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      description: data['description'] ?? '',
      amount: (data['amount'] ?? 0.0).toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      category: data['category'] ?? '',
      accountId: data['accountId'] ?? '',
      type: data['type'] ?? 'expense',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'category': category,
      'accountId': accountId,
      'type': type,
    };
  }
}

// --- Tela de Login ---
class LoginScreen extends StatefulWidget {
  final Function(ThemeMode) toggleTheme;
  final ThemeMode currentThemeMode;

  const LoginScreen({super.key, required this.toggleTheme, required this.currentThemeMode});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.redAccent : primaryGreen),
    );
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Por favor, preencha email e senha.');
      return;
    }
    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userId = userCredential.user!.uid;
      await FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').add({
        'name': 'Carteira',
        'type': 'cash',
        'balance': 0.0,
        'iconCodePoint': Icons.account_balance_wallet.codePoint,
        'iconFontFamily': 'MaterialIcons',
        'colorValue': secondaryBlue.value,
      });

      _showMessage('Conta criada com sucesso!', isError: false);
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Erro ao criar conta.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Por favor, preencha email e senha.');
      return;
    }
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      _showMessage(e.message ?? 'Erro ao fazer login.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  // Função para recuperar senha
  Future<void> _resetPassword() async {
    final TextEditingController resetEmailController = TextEditingController();
    
    if (_emailController.text.isNotEmpty) {
      resetEmailController.text = _emailController.text;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Redefinir Senha"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Digite seu e-mail para receber o link de redefinição."),
              const SizedBox(height: 16),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "E-mail",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text("Cancelar"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text("Enviar"),
              onPressed: () async {
                final email = resetEmailController.text.trim();
                if (email.isEmpty) {
                   return; 
                }
                Navigator.of(context).pop();
                
                try {
                   await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                   if (mounted) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text('Link enviado para $email!'), backgroundColor: Colors.green),
                     );
                   }
                } on FirebaseAuthException catch(e) {
                   if (mounted) {
                     ScaffoldMessenger.of(context).showSnackBar(
                       SnackBar(content: Text(e.message ?? 'Erro ao enviar.'), backgroundColor: Colors.red),
                     );
                   }
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 120,
                  child: Image.asset(
                    'assets/Logo_MiPoupe2.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.savings_rounded, size: 80, color: primaryGreen),
                          Text("MiPoupe", style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Bem-vindo ao MiPoupe', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 40),
                TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  ElevatedButton(onPressed: _signIn, child: const Text('Entrar', style: TextStyle(fontSize: 18))),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _signUp,
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), side: BorderSide(color: Theme.of(context).primaryColor, width: 1.5)),
                    child: Text('Criar nova conta', style: TextStyle(fontSize: 18, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
                  ),
                  // BOTÃO: ESQUECI MINHA SENHA
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _resetPassword,
                    child: const Text("Esqueci minha senha", style: TextStyle(color: Colors.grey, decoration: TextDecoration.underline)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Home Screen ---
class HomeScreen extends StatefulWidget {
  final User user;
  final Function(ThemeMode) toggleTheme;
  final ThemeMode initialThemeMode;

  const HomeScreen({super.key, required this.user, required this.toggleTheme, required this.initialThemeMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late ThemeMode _currentThemeMode;
  bool _notificationsEnabled = true; 

  @override
  void initState() {
    super.initState();
    _currentThemeMode = widget.initialThemeMode;
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  void _handleThemeChange(ThemeMode themeMode) {
    setState(() {
      _currentThemeMode = themeMode;
    });
    widget.toggleTheme(themeMode);
  }
  
  void _toggleNotifications(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });
  }

  // Firestore Methods
  Future<void> _addTransaction({required String description, required String amount, required String type, required String category, required String accountId}) async {
    if (description.isEmpty || amount.isEmpty || category.isEmpty || accountId.isEmpty) return;
    final double? parsedAmount = double.tryParse(amount.replaceAll(',', '.'));
    if (parsedAmount == null || parsedAmount <= 0) return;
    final finalAmount = type == 'expense' ? -parsedAmount.abs() : parsedAmount.abs();
    final userId = widget.user.uid;

    try {
      final batch = FirebaseFirestore.instance.batch();
      final transRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').doc();
      batch.set(transRef, {
        'description': description,
        'amount': finalAmount,
        'date': Timestamp.now(),
        'category': category,
        'accountId': accountId,
        'type': type,
      });
      final accountRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(accountId);
      batch.update(accountRef, {'balance': FieldValue.increment(finalAmount)});
      await batch.commit();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Salvo!'), backgroundColor: primaryGreen));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao salvar.'), backgroundColor: Colors.redAccent));
    }
  }

  // --- NOVO: Função para Editar Transação ---
  Future<void> _updateTransaction(Transaction oldTransaction, String newDesc, String newAmountStr, String newType, String newCategory, String newAccountId) async {
     final double? newAmountParsed = double.tryParse(newAmountStr.replaceAll(',', '.'));
     if (newAmountParsed == null || newAmountParsed <= 0) return;

     final double newAmountSigned = newType == 'expense' ? -newAmountParsed.abs() : newAmountParsed.abs();
     final userId = widget.user.uid;
     
     try {
       final batch = FirebaseFirestore.instance.batch();
       final transRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').doc(oldTransaction.id);

       // 1. Reverter o efeito da transação antiga no saldo da conta original
       final oldAccountRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(oldTransaction.accountId);
       // Se era despesa (-100), para reverter somamos 100. Se era receita (+100), subtraímos 100. 
       // Ou seja: subtraímos o valor (que já tem sinal). - (-100) = +100.
       batch.update(oldAccountRef, {'balance': FieldValue.increment(-oldTransaction.amount)});

       // 2. Aplicar o efeito da nova transação na nova conta (pode ser a mesma)
       final newAccountRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(newAccountId);
       batch.update(newAccountRef, {'balance': FieldValue.increment(newAmountSigned)});

       // 3. Atualizar os dados da transação
       batch.update(transRef, {
         'description': newDesc,
         'amount': newAmountSigned,
         'type': newType,
         'category': newCategory,
         'accountId': newAccountId,
       });

       await batch.commit();
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Atualizado!'), backgroundColor: primaryGreen));
     } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao atualizar: $e'), backgroundColor: Colors.redAccent));
     }
  }

  // --- NOVO: Função para Deletar Transação ---
  Future<void> _deleteTransaction(Transaction transaction) async {
    final userId = widget.user.uid;
    try {
      final batch = FirebaseFirestore.instance.batch();
      // 1. Reverter saldo
      final accountRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(transaction.accountId);
      batch.update(accountRef, {'balance': FieldValue.increment(-transaction.amount)});
      
      // 2. Deletar documento
      final transRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').doc(transaction.id);
      batch.delete(transRef);

      await batch.commit();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excluído!'), backgroundColor: Colors.redAccent));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao excluir: $e'), backgroundColor: Colors.redAccent));
    }
  }


  Future<void> _performTransfer({required String fromAccountId, required String toAccountId, required double amount}) async {
    if (fromAccountId == toAccountId) return;
    final userId = widget.user.uid;
    try {
      final batch = FirebaseFirestore.instance.batch();
      final fromAccRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(fromAccountId);
      final toAccRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').doc(toAccountId);
      batch.update(fromAccRef, {'balance': FieldValue.increment(-amount)});
      batch.update(toAccRef, {'balance': FieldValue.increment(amount)});
      final outTransRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').doc();
      batch.set(outTransRef, {'description': 'Transferência Env.', 'amount': -amount, 'date': Timestamp.now(), 'category': 'Transferência', 'accountId': fromAccountId, 'type': 'expense'});
      final inTransRef = FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').doc();
      batch.set(inTransRef, {'description': 'Transferência Rec.', 'amount': amount, 'date': Timestamp.now(), 'category': 'Transferência', 'accountId': toAccountId, 'type': 'income'});
      await batch.commit();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transferência realizada!'), backgroundColor: primaryGreen));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro na transferência.'), backgroundColor: Colors.redAccent));
    }
  }

  void _showNotificationsSheet(BuildContext context, List<Transaction> transactions) {
    if (!_notificationsEnabled) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('As notificações estão desativadas.'), backgroundColor: Colors.grey));
       return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Notificações Recentes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Divider(),
              Expanded(
                child: transactions.isEmpty 
                ? const Center(child: Text("Nenhuma atualização recente."))
                : ListView.builder(
                  itemCount: transactions.length > 10 ? 10 : transactions.length,
                  itemBuilder: (context, index) {
                    final t = transactions[index];
                    final isExpense = t.type == 'expense';
                    return ListTile(
                      leading: Icon(
                        isExpense ? Icons.arrow_circle_up : Icons.arrow_circle_down, 
                        color: isExpense ? Colors.redAccent : primaryGreen
                      ),
                      title: Text(isExpense ? "Pagamento realizado" : "Dinheiro recebido"),
                      subtitle: Text("${t.description} - ${DateFormat('dd/MM HH:mm').format(t.date)}"),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // --- NOVO: Sheet para Editar ---
  void _showEditTransactionSheet(BuildContext context, List<Account> accounts, Transaction transaction) {
    final descriptionController = TextEditingController(text: transaction.description);
    // O valor no DB tem sinal (negativo para despesa). Removemos o sinal para exibir no input.
    final amountController = TextEditingController(text: transaction.amount.abs().toStringAsFixed(2).replaceAll('.', ','));
    String transactionType = transaction.type;
    String? selectedCategory = transaction.category;
    String? selectedAccountId = transaction.accountId;
    
    // Verificação de segurança caso a conta ou categoria antiga não existam mais nas listas
    // (Em um app real, você trataria isso melhor, mas aqui vamos garantir que não quebre)
    // Vamos assumir que as listas de accounts e categorias (estáticas) contém os valores.

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Editar Transação', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  SegmentedButton<String>(
                    style: SegmentedButton.styleFrom(
                      foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: transactionType == 'expense' ? Colors.redAccent : primaryGreen,
                    ),
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Despesa'), icon: Icon(Icons.arrow_upward)),
                      ButtonSegment(value: 'income', label: Text('Receita'), icon: Icon(Icons.arrow_downward)),
                    ],
                    selected: {transactionType},
                    onSelectionChanged: (Set<String> newSelection) => setModalState(() => transactionType = newSelection.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Descrição', prefixIcon: Icon(Icons.label_outline))),
                  const SizedBox(height: 16),
                  TextField(controller: amountController, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor (R\$)', prefixText: "R\$ ")),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.category_outlined)),
                    value: selectedCategory,
                    items: _categories.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setModalState(() => selectedCategory = v),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Conta', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                    value: selectedAccountId,
                    items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                    onChanged: (v) => setModalState(() => selectedAccountId = v),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (selectedCategory != null && selectedAccountId != null) {
                        _updateTransaction(
                          transaction,
                          descriptionController.text, 
                          amountController.text, 
                          transactionType, 
                          selectedCategory!, 
                          selectedAccountId!
                        );
                        Navigator.pop(context); // Fecha Sheet de Edição
                        Navigator.pop(context); // Fecha Sheet de Detalhes (que estava embaixo)
                      }
                    },
                    child: const Text('Atualizar Transação'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.user.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userId).collection('accounts').snapshots(),
      builder: (context, accountsSnapshot) {
        if (!accountsSnapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final accounts = accountsSnapshot.data!.docs.map((doc) => Account.fromFirestore(doc)).toList();
        final totalBalance = accounts.fold(0.0, (sum, acc) => sum + acc.balance);

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').doc(userId).collection('transactions').orderBy('date', descending: true).snapshots(),
          builder: (context, transactionsSnapshot) {
             if (!transactionsSnapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
             final transactions = transactionsSnapshot.data!.docs.map((doc) => Transaction.fromFirestore(doc)).toList();

             final List<Widget> pages = [
                HomePageContent(
                  transactions: transactions,
                  accounts: accounts,
                  onAddTransaction: ({String initialType = 'expense'}) => _showAddTransactionSheet(context, accounts, initialType: initialType),
                  // --- PASSANDO NOVOS CALLBACKS ---
                  onEditTransaction: (t) => _showEditTransactionSheet(context, accounts, t),
                  onDeleteTransaction: (t) => _deleteTransaction(t),
                  // --------------------------------
                  totalBalance: totalBalance,
                ),
                ReportsScreen(transactions: transactions),
                WalletScreen(
                  accounts: accounts,
                  transactions: transactions,
                  categories: _categories,
                  onAddTransaction: ({String initialType = 'expense'}) => _showAddTransactionSheet(context, accounts, initialType: initialType),
                  onTransfer: _performTransfer,
                  showTransferSheet: () => _showTransferSheet(context, accounts),
                ),
                SettingsScreen(
                  toggleTheme: _handleThemeChange, 
                  currentThemeMode: _currentThemeMode, 
                  onSignOut: _signOut,
                  notificationsEnabled: _notificationsEnabled,
                  onToggleNotifications: _toggleNotifications,
                ),
             ];

             return Scaffold(
                appBar: AppBar(
                  title: Text(_selectedIndex == 2 ? 'Minha Carteira' : 'MiPoupe', style: const TextStyle(fontWeight: FontWeight.bold)),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: [
                    IconButton(
                      onPressed: () => _showNotificationsSheet(context, transactions), 
                      icon: Icon(
                        _notificationsEnabled ? Icons.notifications_active : Icons.notifications_off_outlined,
                        color: _notificationsEnabled ? Theme.of(context).iconTheme.color : Colors.grey,
                      )
                    ),
                    IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
                  ],
                ),
                body: pages[_selectedIndex],
                floatingActionButton: FloatingActionButton(
                  onPressed: () => _showAddTransactionSheet(context, accounts),
                  backgroundColor: secondaryBlue,
                  child: const Icon(Icons.add, color: Colors.white,),
                ),
                floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
                bottomNavigationBar: BottomAppBar(
                  shape: const CircularNotchedRectangle(),
                  notchMargin: 8.0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      IconButton(icon: Icon(Icons.home, color: _selectedIndex == 0 ? secondaryBlue : Colors.grey), onPressed: () => _onItemTapped(0)),
                      IconButton(icon: Icon(Icons.bar_chart, color: _selectedIndex == 1 ? secondaryBlue : Colors.grey), onPressed: () => _onItemTapped(1)),
                      const SizedBox(width: 40),
                      IconButton(icon: Icon(Icons.account_balance_wallet_outlined, color: _selectedIndex == 2 ? secondaryBlue : Colors.grey), onPressed: () => _onItemTapped(2)),
                      IconButton(icon: Icon(Icons.settings_outlined, color: _selectedIndex == 3 ? secondaryBlue : Colors.grey), onPressed: () => _onItemTapped(3)),
                    ],
                  ),
                ),
             );
          },
        );
      },
    );
  }

  final Map<String, IconData> _categories = {
    'Salário': Icons.work, 'Investimentos': Icons.trending_up, 'Moradia': Icons.home,
    'Alimentação': Icons.restaurant, 'Transporte': Icons.directions_car, 'Saúde': Icons.local_hospital,
    'Educação': Icons.school, 'Lazer': Icons.movie, 'Outros': Icons.more_horiz,
  };

  void _showAddTransactionSheet(BuildContext context, List<Account> accounts, {String initialType = 'expense'}) {
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();
    String transactionType = initialType;
    String? selectedCategory;
    String? selectedAccountId = accounts.isNotEmpty ? accounts.first.id : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Adicionar Transação', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  SegmentedButton<String>(
                    style: SegmentedButton.styleFrom(
                      foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: transactionType == 'expense' ? Colors.redAccent : primaryGreen,
                    ),
                    segments: const [
                      ButtonSegment(value: 'expense', label: Text('Despesa'), icon: Icon(Icons.arrow_upward)),
                      ButtonSegment(value: 'income', label: Text('Receita'), icon: Icon(Icons.arrow_downward)),
                    ],
                    selected: {transactionType},
                    onSelectionChanged: (Set<String> newSelection) => setModalState(() => transactionType = newSelection.first),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Descrição', prefixIcon: Icon(Icons.label_outline))),
                  const SizedBox(height: 16),
                  TextField(controller: amountController, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor (R\$)', prefixText: "R\$ ")),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.category_outlined)),
                    value: selectedCategory,
                    items: _categories.keys.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setModalState(() => selectedCategory = v),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Conta', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                    value: selectedAccountId,
                    items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                    onChanged: (v) => setModalState(() => selectedAccountId = v),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (selectedCategory != null && selectedAccountId != null) {
                        _addTransaction(description: descriptionController.text, amount: amountController.text, type: transactionType, category: selectedCategory!, accountId: selectedAccountId!);
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Salvar Transação'),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showTransferSheet(BuildContext context, List<Account> accounts) {
    final amountController = TextEditingController();
    String? fromAccountId = accounts.isNotEmpty ? accounts.first.id : null;
    String? toAccountId = accounts.length > 1 ? accounts[1].id : null;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               const Text('Transferência', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
               const SizedBox(height: 20),
               DropdownButtonFormField(
                 value: fromAccountId,
                 items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                 onChanged: (v) => setModalState(() => fromAccountId = v),
                 decoration: const InputDecoration(labelText: 'De'),
               ),
               const SizedBox(height: 16),
               DropdownButtonFormField(
                 value: toAccountId,
                 items: accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                 onChanged: (v) => setModalState(() => toAccountId = v),
                 decoration: const InputDecoration(labelText: 'Para'),
               ),
               const SizedBox(height: 16),
               TextField(controller: amountController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Valor')),
               const SizedBox(height: 24),
               ElevatedButton(
                 onPressed: () {
                   final amt = double.tryParse(amountController.text.replaceAll(',', '.'));
                   if (amt != null && fromAccountId != null && toAccountId != null) {
                     _performTransfer(fromAccountId: fromAccountId!, toAccountId: toAccountId!, amount: amt);
                     Navigator.pop(context);
                   }
                 },
                 child: const Text('Confirmar'),
               )
            ],
          ),
        ),
      )
    );
  }

}

// --- Conteúdo da Home ---
class HomePageContent extends StatefulWidget {
  final List<Transaction> transactions; 
  final List<Account> accounts;
  final Function({String initialType}) onAddTransaction;
  final Function(Transaction) onEditTransaction;   // NOVO
  final Function(Transaction) onDeleteTransaction; // NOVO
  final double totalBalance;

  const HomePageContent({
    super.key, 
    required this.transactions, 
    required this.accounts, 
    required this.onAddTransaction,
    required this.onEditTransaction,   // NOVO
    required this.onDeleteTransaction, // NOVO
    required this.totalBalance
  });

  @override
  State<HomePageContent> createState() => _HomePageContentState();
}

class _HomePageContentState extends State<HomePageContent> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    final balanceCard = BalanceDisplay(
      balance: widget.totalBalance,
      isVisible: _isBalanceVisible,
      onToggleVisibility: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
      title: 'Saldo Atual',
    );
    
    if (widget.transactions.isEmpty) return ListView(children: [balanceCard, const SizedBox(height: 50), const Center(child: Text("Sem transações."))]);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        balanceCard,
        const SizedBox(height: 24),
        Row(
          children: [
             Expanded(child: ElevatedButton.icon(onPressed: () => widget.onAddTransaction(initialType: 'income'), icon: const Icon(Icons.arrow_downward), label: const Text('Receita'), style: ElevatedButton.styleFrom(backgroundColor: primaryGreen.withOpacity(0.8), foregroundColor: const Color.fromARGB(255, 0, 70, 15)))),
             const SizedBox(width: 16),
             Expanded(child: ElevatedButton.icon(onPressed: () => widget.onAddTransaction(initialType: 'expense'), icon: const Icon(Icons.arrow_upward), label: const Text('Despesa'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withOpacity(0.8), foregroundColor: const Color.fromARGB(255, 116, 8, 0)))),
          ],
        ),
        const SizedBox(height: 24),
        const Text('Recentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        // Lista simples
        ...widget.transactions.take(5).map((t) => ListTile(
          leading: CircleAvatar(backgroundColor: t.type == 'income' ? primaryGreen.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2), child: Icon(t.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward, color: t.type == 'income' ? primaryGreen : Colors.red)),
          title: Text(t.description),
          subtitle: Text(DateFormat('dd/MM').format(t.date)),
          trailing: Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(t.amount.abs())),
          onTap: () => _showTransactionDetails(context, t, widget.accounts), // CLIQUE PARA DETALHES
        )),
      ],
    );
  }

  // Função local para mostrar detalhes da transação (e acionar edição)
  void _showTransactionDetails(BuildContext context, Transaction transaction, List<Account> allAccounts) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        final Account? account = allAccounts.firstWhereOrNull((a) => a.id == transaction.accountId); 
        
        Widget buildDetailRow(BuildContext context, String title, String value, IconData icon, {Color? color}) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color ?? Theme.of(context).primaryColor, size: 20),
                const SizedBox(width: 12),
                SizedBox(width: 100, child: Text(title, style: Theme.of(context).textTheme.bodySmall)),
                Expanded(child: Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: color ?? Theme.of(context).textTheme.bodyLarge?.color), textAlign: TextAlign.end)),
              ],
            ),
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Detalhes da Transação', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
              const Divider(),
              buildDetailRow(context, 'Descrição', transaction.description, Icons.description),
              buildDetailRow(context, 'Valor', NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(transaction.amount.abs()), transaction.amount >= 0 ? Icons.add_circle_outline : Icons.remove_circle_outline, color: transaction.amount >= 0 ? primaryGreen : Colors.redAccent),
              buildDetailRow(context, 'Tipo', transaction.amount >= 0 ? 'Receita' : 'Despesa', Icons.swap_vert),
              buildDetailRow(context, 'Categoria', transaction.category, Icons.category),
              buildDetailRow(context, 'Conta', account?.name ?? 'Não Encontrada', Icons.account_balance_wallet_outlined),
              buildDetailRow(context, 'Data', DateFormat('dd/MM/yyyy - HH:mm').format(transaction.date), Icons.calendar_today),
              
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onDeleteTransaction(transaction); // DELETAR
                    },
                    child: const Text('Excluir', style: TextStyle(color: Colors.redAccent)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      // Chama o callback de edição que abrirá o sheet de edição no pai
                      widget.onEditTransaction(transaction); // EDITAR
                    },
                    child: const Text('Editar'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- Wallet Screen (Estilizada) ---
class WalletScreen extends StatefulWidget {
  final List<Account> accounts;
  final List<Transaction> transactions;
  final Map<String, IconData> categories;
  final Function({String initialType}) onAddTransaction;
  final Function({required String fromAccountId, required String toAccountId, required double amount}) onTransfer;
  final VoidCallback showTransferSheet; 

  const WalletScreen({
    super.key,
    required this.accounts,
    required this.transactions,
    required this.categories,
    required this.onAddTransaction,
    required this.onTransfer,
    required this.showTransferSheet,
  });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _isBalanceVisible = true;
  String? _expandedAccountId;
  final Map<String, Color> _chartColors = {
    'Alimentação': Colors.red, 'Moradia': Colors.orange, 'Transporte': Colors.yellow,
    'Saúde': Colors.blue, 'Lazer': Colors.purple, 'Salário': primaryGreen,
    'Investimentos': secondaryBlue, 'Outros': Colors.grey, 'Transferência': Colors.teal,
  };
  
  @override
  Widget build(BuildContext context) {
    final totalBalance = widget.accounts.fold(0.0, (sum, acc) => sum + acc.balance);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), 
      children: [
        Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF003399), Color(0xFF001A4D)], 
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(color: const Color(0xFF003399).withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))
            ]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Saldo Geral da Carteira", style: TextStyle(color: Colors.white70, fontSize: 16)),
                  IconButton(
                    icon: Icon(_isBalanceVisible ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                    onPressed: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _isBalanceVisible ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(totalBalance) : "R\$ ••••••",
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildSquareActionButton(
              Icons.swap_horiz, 
              'Transferir', 
              widget.showTransferSheet, 
              // CORREÇÃO: Fundo condicional (escuro translúcido no Dark, cor sólida no Light)
              isDarkMode ? Colors.white.withOpacity(0.15) : const Color(0xFF3D6CB9).withOpacity(0.15), 
              const Color(0xFF3D6CB9)
            ),
            _buildSquareActionButton(
              Icons.payments_outlined, 
              'Pagamento', 
              () {}, 
              // CORREÇÃO: Fundo condicional
              isDarkMode ? Colors.white.withOpacity(0.15) : const Color(0xFFE57373).withOpacity(0.15), 
              const Color(0xFFE57373)
            ), 
            _buildSquareActionButton(
              Icons.add_circle_outline, 
              'Nova Transação', 
              () => widget.onAddTransaction(), 
              // CORREÇÃO: Fundo condicional
              isDarkMode ? Colors.white.withOpacity(0.15) : const Color(0xFF4CAF50).withOpacity(0.15), 
              const Color(0xFF4CAF50)
            ),
          ],
        ),

        const SizedBox(height: 30),

        const Text('Contas Individuais', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))]
          ),
          child: Column(
            children: widget.accounts.asMap().entries.map((entry) {
              final index = entry.key;
              final account = entry.value;
              return _buildAccountTile(account, index == widget.accounts.length - 1);
            }).toList(),
          ),
        ),

        const SizedBox(height: 30),

        const Text('Análise de Gastos', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildCategorySummary(),
      ],
    );
  }

  Widget _buildSquareActionButton(IconData icon, String label, VoidCallback onTap, Color bgColor, Color iconColor) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 12, color: iconColor, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildAccountTile(Account account, bool isLast) {
    final isExpanded = _expandedAccountId == account.id;
    final accountTrans = widget.transactions.where((t) => t.accountId == account.id).take(3).toList();
    final isDarkMode = Theme.of(context).brightness == Brightness.dark; // Verificação do tema
    
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
             padding: const EdgeInsets.all(8),
             decoration: BoxDecoration(color: account.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
             child: Icon(account.icon, color: account.color),
          ),
          title: Text(account.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(account.type.capitalize(), style: const TextStyle(color: Colors.grey)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isBalanceVisible ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(account.balance) : '••••••',
                // CORREÇÃO: Cor branca se for dark mode, cor da conta se for light mode
                style: TextStyle(fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : account.color, fontSize: 15),
              ),
              const SizedBox(width: 8),
              Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, color: Colors.grey),
            ],
          ),
          onTap: () => setState(() => _expandedAccountId = isExpanded ? null : account.id),
        ),
        if (isExpanded) 
          Container(
            color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.5),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Últimas movimentações", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 8),
                if (accountTrans.isEmpty) const Text("Nenhuma transação recente.", style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                ...accountTrans.map((t) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.description, style: const TextStyle(fontSize: 14)),
                      Text(
                        NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(t.amount),
                        style: TextStyle(fontSize: 14, color: t.amount < 0 ? Colors.red : primaryGreen, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ))
              ],
            ),
          ),
        if (!isLast) Divider(height: 1, color: Colors.grey.withOpacity(0.2), indent: 20, endIndent: 20),
      ],
    );
  }

  Widget _buildCategorySummary() {
     final expenseTransactions = widget.transactions.where((t) => t.amount < 0 && t.category != 'Transferência').toList();
     if (expenseTransactions.isEmpty) {
       return Container(
         padding: const EdgeInsets.all(24),
         decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
         child: const Center(child: Text('Ainda não há despesas para gerar gráficos.')),
       );
     }
     
     final Map<String, double> categoryTotals = expenseTransactions.groupFoldBy<String, double>(
      (t) => t.category, (previous, t) => (previous ?? 0.0) + t.amount.abs(),
    );
    final double totalExpenses = categoryTotals.values.fold(0.0, (sum, val) => sum + val);
    final entries = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

     return Container(
       decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
       padding: const EdgeInsets.all(20),
       child: Column(
         children: [
           SizedBox(
             height: 200,
             child: PieChart(PieChartData(
               sections: entries.map((entry) {
                 final percentage = (entry.value / totalExpenses) * 100;
                 return PieChartSectionData(
                   color: _chartColors[entry.key] ?? Colors.grey,
                   value: entry.value,
                   title: '${percentage.toStringAsFixed(0)}%',
                   radius: 50,
                   titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                 );
               }).toList(),
               sectionsSpace: 2,
               centerSpaceRadius: 40,
             )),
           ),
           const SizedBox(height: 16),
           Column(
             children: entries.take(3).map((e) => Padding(
               padding: const EdgeInsets.symmetric(vertical: 4),
               child: Row(
                 children: [
                   Container(width: 10, height: 10, decoration: BoxDecoration(color: _chartColors[e.key] ?? Colors.grey, shape: BoxShape.circle)),
                   const SizedBox(width: 8),
                   Text(e.key),
                   const Spacer(),
                   Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(e.value), style: const TextStyle(fontWeight: FontWeight.bold))
                 ],
               ),
             )).toList(),
           )
         ],
       ),
     );
  }
}

// --- TELA DE RELATÓRIOS (CORRIGIDA E COMPLETA) ---
class ReportsScreen extends StatefulWidget {
  final List<Transaction> transactions;
  const ReportsScreen({super.key, required this.transactions});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _focusedDate = DateTime.now();

  void _updateMonth(int months) {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + months);
    });
  }
  
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _focusedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null && picked != _focusedDate) {
      setState(() {
        _focusedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthTrans = widget.transactions.where((t) =>
      t.date.year == _focusedDate.year && t.date.month == _focusedDate.month && t.category != 'Transferência'
    ).toList();

    final income = monthTrans.where((t) => t.type == 'income').fold(0.0, (sum, t) => sum + t.amount);
    final expense = monthTrans.where((t) => t.type == 'expense').fold(0.0, (sum, t) => sum + t.amount);
    final balance = income + expense;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHeader(),
        const SizedBox(height: 24),
        _buildReportCard(
            title: "Total de Receitas",
            amount: income,
            icon: Icons.arrow_downward,
            color: primaryGreen,
            bgColor: primaryGreen.withOpacity(0.1)
        ),
        const SizedBox(height: 16),
        _buildReportCard(
            title: "Total de Despesas",
            amount: expense.abs(),
            icon: Icons.arrow_upward,
            color: Colors.redAccent,
            bgColor: Colors.redAccent.withOpacity(0.1)
        ),
        const SizedBox(height: 16),
        _buildReportCard(
            title: "Saldo do Mês",
            amount: balance,
            icon: Icons.account_balance_wallet,
            color: secondaryBlue,
            bgColor: secondaryBlue.withOpacity(0.1)
        ),
      ],
    );
  }

  Widget _buildHeader() {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // COR DINÂMICA
        borderRadius: BorderRadius.circular(12),
        // EFEITO DE RELEVO MAIS FORTE NO MODO CLARO
        border: isLight ? Border.all(color: Colors.grey.shade400, width: 1.5) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isLight ? 0.3 : 0.1), // Sombra mais forte no light
            blurRadius: isLight ? 8 : 5,
            offset: isLight ? const Offset(0, 4) : const Offset(0, 2)
          )
        ]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(onPressed: () => _updateMonth(-1), icon: const Icon(Icons.chevron_left)),
          GestureDetector(
            onTap: _pickDate,
            child: Row(
              children: [
                Text(
                  DateFormat('MMMM yyyy', 'pt_BR').format(_focusedDate).capitalize(),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color), // COR DINÂMICA
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today, size: 20, color: primaryGreen),
              ],
            ),
          ),
          IconButton(onPressed: () => _updateMonth(1), icon: const Icon(Icons.chevron_right)),
        ],
      ),
    );
  }

  Widget _buildReportCard({required String title, required double amount, required IconData icon, required Color color, required Color bgColor}) {
      final isLight = Theme.of(context).brightness == Brightness.light;
      return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Theme.of(context).cardColor, // COR DINÂMICA
              borderRadius: BorderRadius.circular(16),
              // EFEITO DE RELEVO MAIS FORTE NO MODO CLARO
              border: isLight ? Border.all(color: Colors.grey.shade400, width: 1.5) : null,
              boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(isLight ? 0.3 : 0.1), // Sombra mais forte no light
                    blurRadius: isLight ? 12 : 10,
                    offset: isLight ? const Offset(0, 6) : const Offset(0, 4)
                  )
              ]
          ),
          child: Row(
              children: [
                  CircleAvatar(
                      radius: 24,
                      backgroundColor: bgColor,
                      child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 20),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          Text(title, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 14)), // COR DINÂMICA
                          const SizedBox(height: 4),
                          Text(
                              NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(amount),
                              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)
                          )
                      ]
                  )
              ]
          )
      );
  }
}

class SettingsScreen extends StatelessWidget {
  final Function(ThemeMode) toggleTheme;
  final ThemeMode currentThemeMode;
  final VoidCallback onSignOut;
  final bool notificationsEnabled; // Novo
  final ValueChanged<bool> onToggleNotifications; // Novo

  const SettingsScreen({
    super.key, 
    required this.toggleTheme, 
    required this.currentThemeMode, 
    required this.onSignOut,
    required this.notificationsEnabled, // Novo
    required this.onToggleNotifications, // Novo
  });
  
  // Method to show dialog
  void _showChangePasswordDialog(BuildContext context) {
    final TextEditingController passwordController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Nova Senha'),
          content: TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Digite sua nova senha'),
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Salvar'),
              onPressed: () async {
                if (passwordController.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('A senha deve ter no mínimo 6 caracteres.')));
                  return;
                }
                try {
                  await FirebaseAuth.instance.currentUser?.updatePassword(passwordController.text);
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Senha atualizada com sucesso!'), backgroundColor: Colors.green));
                } on FirebaseAuthException catch (e) {
                  Navigator.of(context).pop();
                  String errorMsg = 'Erro ao atualizar senha.';
                  if (e.code == 'requires-recent-login') {
                    errorMsg = 'Por segurança, faça login novamente para alterar a senha.';
                  }
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg), backgroundColor: Colors.red));
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Configurações',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Divider(color: primaryColor.withOpacity(0.5)),
        
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.dark_mode, color: primaryColor),
          title: const Text("Modo Escuro"),
          trailing: Switch(
            value: currentThemeMode == ThemeMode.dark,
            onChanged: (val) => toggleTheme(val ? ThemeMode.dark : ThemeMode.light),
          ),
        ),
        Divider(color: primaryColor.withOpacity(0.5)),

        // --- NOVA LABEL AZUL (NOTIFICAÇÕES) ---
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.notifications_active, color: primaryColor),
          title: const Text('Notificações'),
          subtitle: Text(notificationsEnabled ? 'Ativas' : 'Desativadas'),
          trailing: Switch(
            value: notificationsEnabled, 
            onChanged: (bool value) {
               onToggleNotifications(value);
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text('Notificações ${value ? 'Ativadas' : 'Desativadas'}')),
               );
            },
          ),
        ),
        Divider(color: primaryColor.withOpacity(0.5)),
        
        // --- NOVO BOTÃO: REDEFINIR SENHA ---
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.lock_outline, color: primaryColor), // Using lock_outline as safe bet
          title: const Text('Redefinir Senha'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showChangePasswordDialog(context),
        ),
        Divider(color: primaryColor.withOpacity(0.5)),

        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text("Sair da Conta"),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          ),
        )
      ],
    );
  }
}

class BalanceDisplay extends StatelessWidget {
  final double balance;
  final bool isVisible;
  final Function() onToggleVisibility;
  final String title;
  const BalanceDisplay({super.key, required this.balance, required this.isVisible, required this.onToggleVisibility, required this.title});
  @override
  Widget build(BuildContext context) {
    return Card(
      color: secondaryBlue,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(title, style: const TextStyle(color: Colors.white)),
              IconButton(icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility, color: Colors.white), onPressed: onToggleVisibility)
            ]),
            Text(isVisible ? "R\$ ${balance.toStringAsFixed(2)}" : "R\$ --,--", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}