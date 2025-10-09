// IMPORTANTE: Para este código funcionar, adicione a seguinte dependência
// no seu arquivo `pubspec.yaml` para formatação de datas e moeda:
//
// dependencies:
//   flutter:
//     sdk: flutter
//   intl: ^0.18.1
//
// E adicione a pasta de assets ao pubspec.yaml também:
//
// flutter:
//   uses-material-design: true
//   assets:
//     - assets/
//
// Depois de adicionar, rode `flutter pub get` no terminal.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

// --- Paleta de Cores ---
const Color lightGray = Color(0xFFEBE8E9);
const Color primaryGreen = Color(0xFF1BDE45);
const Color secondaryBlue = Color(0xFF013794);
const Color darkBlue = Color(0xFF001656);
const Color almostBlack = Color(0xFF030302);

// Ponto de entrada principal para a aplicação Flutter.
void main() {
  // Inicializa a formatação de data para o local pt_BR
  initializeDateFormatting('pt_BR', null).then((_) {
    runApp(const MiPoupeApp());
  });
}

// O widget raiz da aplicação.
class MiPoupeApp extends StatelessWidget {
  const MiPoupeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiPoupe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Tema principal do aplicativo
        primaryColor: primaryGreen,
        scaffoldBackgroundColor: lightGray,
        fontFamily: 'Roboto',

        // Estilo para os campos de texto.
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          labelStyle: const TextStyle(color: almostBlack),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: secondaryBlue, width: 2.0),
          ),
        ),
        // Estilo para botões elevados.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: secondaryBlue, // Cor do texto do botão
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
          ),
        ),
      ),
      // A tela inicial agora é a de Login.
      home: const LoginScreen(),
    );
  }
}

// --- Tela de Login e Registro ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Lista local para simular um banco de dados de usuários.
  static final List<Map<String, String>> _registeredUsers = [];

  // Controladores para os campos de texto.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  // Estado para controlar a visibilidade da senha.
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  void _showMessage(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : primaryGreen,
      ),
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
    await Future.delayed(const Duration(milliseconds: 500));

    final userExists = _registeredUsers.any((user) => user['email'] == email);

    if (userExists) {
      _showMessage('Este e-mail já está cadastrado. Tente fazer o login.');
    } else {
      _registeredUsers.add({'email': email, 'password': password});
      _showMessage('Conta criada com sucesso! Por favor, faça o login.', isError: false);
      _emailController.clear();
      _passwordController.clear();
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Por favor, preencha email e senha.');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      final user = _registeredUsers.firstWhere(
        (user) => user['email'] == email,
        orElse: () => {},
      );

      if (user.isEmpty) {
        _showMessage('Usuário não encontrado. Crie uma nova conta.');
      } else if (user['password'] == password) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
        return;
      } else {
        _showMessage('Senha incorreta. Tente novamente.');
      }
    } catch (e) {
      _showMessage('Ocorreu um erro. Tente novamente.');
    }

    if (mounted) setState(() => _isLoading = false);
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
                // Logo
                Image.asset('assets/Logo_MiPoupe2.png', height: 120),
                const SizedBox(height: 24),
                const Text('Bem-vindo ao MiPoupe', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: almostBlack)),
                const SizedBox(height: 8),
                Text('Organize suas finanças com facilidade.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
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
                  const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(secondaryBlue),))
                else ...[
                  ElevatedButton(onPressed: _signIn, child: const Text('Entrar', style: TextStyle(fontSize: 18))),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _signUp,
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), side: const BorderSide(color: secondaryBlue, width: 1.5)),
                    child: const Text('Criar nova conta', style: TextStyle(fontSize: 18, color: secondaryBlue, fontWeight: FontWeight.bold)),
                  )
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- Estrutura Principal com Navegação ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final List<Map<String, dynamic>> _transactions = [];

  void _onItemTapped(int index) {
    if (index > 1) return; 
    setState(() {
      _selectedIndex = index;
    });
  }

  void _signOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _addTransaction({required String name, required String amount, required String type}) {
    if (name.isEmpty || amount.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, preencha todos os campos.'), backgroundColor: Colors.orange));
      return;
    }

    final double? parsedAmount = double.tryParse(amount.replaceAll(',', '.'));
    if (parsedAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Valor inválido.'), backgroundColor: Colors.redAccent));
      return;
    }

    final finalAmount = type == 'expense' ? -parsedAmount.abs() : parsedAmount.abs();

    setState(() {
      _transactions.add({
        'name': name,
        'amount': finalAmount,
        'type': type,
        'timestamp': DateTime.now(),
      });
      _transactions.sort((a, b) => (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime));
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomePage(transactions: _transactions, onAddTransaction: _showAddTransactionSheet),
      ReportsScreen(transactions: _transactions),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MiPoupe', style: TextStyle(fontWeight: FontWeight.bold, color: almostBlack)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: almostBlack),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(onPressed: _showAddTransactionSheet, child: const Icon(Icons.add, color: Colors.white,), backgroundColor: secondaryBlue),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(icon: Icon(Icons.home, color: _selectedIndex == 0 ? secondaryBlue : Colors.grey[600]), onPressed: () => _onItemTapped(0)),
            IconButton(icon: Icon(Icons.bar_chart, color: _selectedIndex == 1 ? secondaryBlue : Colors.grey[600]), onPressed: () => _onItemTapped(1)),
            const SizedBox(width: 40),
            IconButton(icon: Icon(Icons.account_balance_wallet_outlined, color: _selectedIndex == 2 ? secondaryBlue : Colors.grey[600]), onPressed: () => _onItemTapped(2)),
            IconButton(icon: Icon(Icons.settings_outlined, color: _selectedIndex == 3 ? secondaryBlue : Colors.grey[600]), onPressed: () => _onItemTapped(3)),
          ],
        ),
      ),
    );
  }

  void _showAddTransactionSheet({String initialType = 'expense'}) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    String transactionType = initialType;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Adicionar Transação', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: almostBlack)),
                  const SizedBox(height: 20),
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nome da Transação')),
                  const SizedBox(height: 16),
                  TextField(controller: amountController, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor (R\$)', prefixText: "R\$ ")),
                  const SizedBox(height: 16),
                  SegmentedButton<String>(
                    style: SegmentedButton.styleFrom(
                      foregroundColor: almostBlack,
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: secondaryBlue,
                    ),
                    segments: const <ButtonSegment<String>>[
                      ButtonSegment<String>(value: 'expense', label: Text('Despesa'), icon: Icon(Icons.arrow_upward)),
                      ButtonSegment<String>(value: 'income', label: Text('Receita'), icon: Icon(Icons.arrow_downward)),
                    ],
                    selected: {transactionType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setModalState(() => transactionType = newSelection.first);
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      _addTransaction(
                        name: nameController.text,
                        amount: amountController.text,
                        type: transactionType,
                      );
                      Navigator.pop(context);
                    },
                    child: const Text('Salvar'),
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
}

// --- Tela Principal (Conteúdo da Home) ---
class HomePage extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;
  final Function({String initialType}) onAddTransaction;

  const HomePage({super.key, required this.transactions, required this.onAddTransaction});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    double totalBalance = widget.transactions.fold(0.0, (sum, item) => sum + (item['amount'] as num));
    
    return widget.transactions.isEmpty
        ? _buildEmptyState(totalBalance)
        : ListView(
            padding: const EdgeInsets.fromLTRB(16,0,16,16),
            children: [
              _buildBalanceCard(totalBalance),
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 24),
              const Text('Transações Recentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: almostBlack)),
              const SizedBox(height: 16),
              _buildTransactionsList(widget.transactions),
            ],
          );
  }

  Widget _buildEmptyState(double balance) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16,0,16,16),
      children: [
        _buildBalanceCard(balance),
        const SizedBox(height: 24),
        _buildActionButtons(),
        const SizedBox(height: 24),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Nenhuma transação encontrada.\nAdicione uma nova no botão '+' abaixo!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(double balance) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [secondaryBlue, darkBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: darkBlue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Saldo Atual', style: TextStyle(color: lightGray, fontSize: 18)),
              IconButton(
                icon: Icon(_isBalanceVisible ? Icons.visibility_off : Icons.visibility, color: lightGray),
                onPressed: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _isBalanceVisible ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(balance) : 'R\$ --,--',
            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(onPressed: () => widget.onAddTransaction(initialType: 'income'), icon: const Icon(Icons.arrow_downward), label: const Text('Receita'), style: ElevatedButton.styleFrom(backgroundColor: primaryGreen.withOpacity(0.1), foregroundColor: primaryGreen, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 12))),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(onPressed: () => widget.onAddTransaction(initialType: 'expense'), icon: const Icon(Icons.arrow_upward), label: const Text('Despesa'), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent, elevation: 0, padding: const EdgeInsets.symmetric(vertical: 12))),
        ),
      ],
    );
  }

  Widget _buildTransactionsList(List<Map<String, dynamic>> transactions) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];
          final double amount = (transaction['amount'] as num).toDouble();
          final bool isIncome = amount >= 0;
          final DateTime date = transaction['timestamp'] as DateTime;
          final String formattedDate = DateFormat('dd/MM/yyyy').format(date);

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isIncome ? primaryGreen.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? primaryGreen : Colors.red),
            ),
            title: Text(transaction['name'], style: const TextStyle(fontWeight: FontWeight.w600, color: almostBlack)),
            subtitle: Text(formattedDate),
            trailing: Text(
              NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(amount.abs()),
              style: TextStyle(color: isIncome ? primaryGreen : Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          );
        },
        separatorBuilder: (context, index) => const Divider(height: 1, indent: 16, endIndent: 16),
      ),
    );
  }
}

// --- Tela de Relatórios ---
class ReportsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> transactions;
  const ReportsScreen({super.key, required this.transactions});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _selectedMonth;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
  }
  
  String _getMonthName(int month) {
    // Usando DateFormat para obter o nome do mês formatado corretamente para pt_BR
    return DateFormat.MMMM('pt_BR').format(DateTime(0, month));
  }

  @override
  Widget build(BuildContext context) {
    final monthlyTransactions = widget.transactions.where((t) => (t['timestamp'] as DateTime).month == _selectedMonth && (t['timestamp'] as DateTime).year == _selectedYear).toList();
    
    final double totalIncome = monthlyTransactions.where((t) => t['type'] == 'income').fold(0.0, (sum, item) => sum + (item['amount'] as num));
    final double totalExpenses = monthlyTransactions.where((t) => t['type'] == 'expense').fold(0.0, (sum, item) => sum + (item['amount'] as num));
    final double netBalance = totalIncome + totalExpenses; // Expenses are already negative

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildMonthSelector(),
        const SizedBox(height: 24),
        if (monthlyTransactions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40.0),
              child: Text(
                'Nenhuma transação para este mês.',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
            ),
          )
        else
          Column(
            children: [
              _buildSummaryCard(
                title: 'Total de Receitas',
                amount: totalIncome,
                color: primaryGreen,
                icon: Icons.arrow_downward,
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                title: 'Total de Despesas',
                amount: totalExpenses.abs(),
                color: Colors.redAccent,
                icon: Icons.arrow_upward,
              ),
              const SizedBox(height: 16),
              _buildSummaryCard(
                title: 'Saldo do Mês',
                amount: netBalance,
                color: netBalance >= 0 ? secondaryBlue : Colors.redAccent,
                icon: Icons.account_balance_wallet_outlined,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedMonth,
          isExpanded: true,
          icon: const Icon(Icons.calendar_today_outlined, color: secondaryBlue),
          items: List.generate(12, (index) {
            return DropdownMenuItem<int>(
              value: index + 1,
              child: Text(
                _getMonthName(index + 1),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: almostBlack),
              ),
            );
          }),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedMonth = value;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildSummaryCard({required String title, required double amount, required Color color, required IconData icon}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                  const SizedBox(height: 4),
                  Text(
                    NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(amount),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

