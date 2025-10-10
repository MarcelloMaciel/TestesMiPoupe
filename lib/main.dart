// IMPORTANTE: Para este código funcionar, adicione as seguintes dependências
// no seu arquivo `pubspec.yaml` para formatação de datas, moeda e gráficos:
//
// dependencies:
//   flutter:
//     sdk: flutter
//   intl: ^0.18.1
//   fl_chart: ^0.68.0  // Necessário para o gráfico de pizza
//   collection: ^1.17.2 // Necessário para GroupedIterable (Resumo por Categoria)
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
// Importação necessária para o gráfico de pizza
import 'package:fl_chart/fl_chart.dart';
// Importação necessária para agrupar transações por categoria
import 'package:collection/collection.dart';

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

// O widget raiz da aplicação, agora gerencia o estado do tema (light/dark).
class MiPoupeApp extends StatefulWidget {
  const MiPoupeApp({super.key});

  @override
  State<MiPoupeApp> createState() => _MiPoupeAppState();
}

class _MiPoupeAppState extends State<MiPoupeApp> {
  ThemeMode _themeMode = ThemeMode.light;

  // Função para alternar o tema, chamada pela SettingsScreen.
  void _toggleTheme(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  // --- TEMAS (Light e Dark) ---

  // Tema Claro (Padrão)
  static final ThemeData lightTheme = ThemeData(
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: lightGray,
    brightness: Brightness.light,
    fontFamily: 'Roboto',
    // Configurações de cores para o tema claro
    cardColor: Colors.white,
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: secondaryBlue, width: 2.0),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: secondaryBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
      ),
    ),
    // Define as cores do Switch para o Tema Claro
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return secondaryBlue;
        }
        return Colors.grey.shade400;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return secondaryBlue.withValues(alpha: 0.5);
        }
        return Colors.grey.shade300;
      }),
    ),
  );

  // Tema Escuro
  static final ThemeData darkTheme = ThemeData(
    primaryColor: primaryGreen, // Cor de destaque
    scaffoldBackgroundColor: almostBlack, // Fundo escuro
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    // Configurações de cores para o tema escuro
    appBarTheme: const AppBarTheme(
      backgroundColor: almostBlack,
      foregroundColor: lightGray,
      iconTheme: IconThemeData(color: lightGray),
    ),
    cardColor: darkBlue, // Cor para cards/containers em modo escuro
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.0),
        borderSide: const BorderSide(color: primaryGreen, width: 2.0),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: almostBlack,
        backgroundColor: primaryGreen, // Botões em verde para destaque
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
      ),
    ),
    // Define as cores do Switch para o Tema Escuro
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryGreen; // Ativo no modo escuro
        }
        return Colors.grey.shade400; // Inativo no modo escuro
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return primaryGreen.withValues(alpha: 0.5); // Trilha ativa no modo escuro
        }
        return Colors.grey.shade700; // Trilha inativa no modo escuro (evita ser invisível)
      }),
    ),
  );


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiPoupe',
      debugShowCheckedModeBanner: false,
      theme: lightTheme, // Tema padrão
      darkTheme: darkTheme, // Tema escuro
      themeMode: _themeMode, // Gerencia qual tema usar
      // Passa a função de alternar tema e o modo atual para o LoginScreen
      home: LoginScreen(toggleTheme: _toggleTheme, currentThemeMode: _themeMode),
    );
  }
}

// --- Definições de Modelos de Dados ---

// Simula a estrutura de uma Conta (Corrente, Poupança, etc.)
class Account {
  final String id;
  final String name;
  final String type; // 'checking', 'savings', 'investment', 'cash'
  final double balance;
  final IconData icon;
  final Color color;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.icon,
    required this.color,
  });
}

// Simula a estrutura de uma Transação
class Transaction {
  final String id;
  final String description;
  final double amount; // Positivo para receitas, negativo para despesas
  final DateTime date;
  final String category;
  final String accountId;
  final String type; // 'income' ou 'expense'

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
    required this.accountId,
    required this.type,
  });
}

// Dados simulados iniciais para a carteira
final List<Account> initialAccounts = [
  Account(id: 'c1', name: 'Conta Corrente', type: 'checking', balance: 5200.50, icon: Icons.credit_card, color: secondaryBlue),
  Account(id: 'c2', name: 'Poupança de Emergência', type: 'savings', balance: 12500.00, icon: Icons.account_balance, color: primaryGreen),
  Account(id: 'c3', name: 'Investimento em Ações', type: 'investment', balance: 8750.75, icon: Icons.trending_up, color: Colors.orange),
  Account(id: 'c4', name: 'Dinheiro Físico', type: 'cash', balance: 150.00, icon: Icons.money, color: Colors.brown),
];

// Transações simuladas iniciais
List<Transaction> initialTransactions = [
  Transaction(id: 't1', description: 'Salário Mensal', amount: 4500.00, date: DateTime.now().subtract(const Duration(days: 1)), category: 'Salário', accountId: 'c1', type: 'income'),
  Transaction(id: 't2', description: 'Aluguel', amount: -1500.00, date: DateTime.now().subtract(const Duration(days: 2)), category: 'Moradia', accountId: 'c1', type: 'expense'),
  Transaction(id: 't3', description: 'Supermercado', amount: -350.50, date: DateTime.now().subtract(const Duration(days: 3)), category: 'Alimentação', accountId: 'c4', type: 'expense'),
  Transaction(id: 't4', description: 'Compra de Ações PETR4', amount: -200.00, date: DateTime.now().subtract(const Duration(days: 4)), category: 'Investimentos', accountId: 'c3', type: 'expense'),
  Transaction(id: 't5', description: 'Venda de Item Antigo', amount: 120.00, date: DateTime.now().subtract(const Duration(days: 5)), category: 'Outros', accountId: 'c4', type: 'income'),
];


// --- Tela de Login e Registro ---
class LoginScreen extends StatefulWidget {
  final Function(ThemeMode) toggleTheme;
  final ThemeMode currentThemeMode;

  const LoginScreen({super.key, required this.toggleTheme, required this.currentThemeMode});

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
            MaterialPageRoute(
              builder: (context) => HomeScreen(
                toggleTheme: widget.toggleTheme,
                initialThemeMode: widget.currentThemeMode,
              ),
            ),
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
                // Logo: Mantido o uso de Image.asset por requisição, embora não seja carregado
                // neste ambiente de arquivo único. Certifique-se de que o arquivo 'assets/logo.png'
                // exista no seu projeto Flutter.
                Image.asset('assets/logo_MiPoupe2.png', height: 120),
                const SizedBox(height: 24),
                const Text('Bem-vindo ao MiPoupe', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Organize suas finanças com facilidade.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color)),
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
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), side: BorderSide(color: Theme.of(context).primaryColor, width: 1.5)),
                    child: Text('Criar nova conta', style: TextStyle(fontSize: 18, color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold)),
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
  final Function(ThemeMode) toggleTheme;
  final ThemeMode initialThemeMode;

  const HomeScreen({super.key, required this.toggleTheme, required this.initialThemeMode});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  // Alterado para usar o modelo de dados Transaction
  final List<Transaction> _transactions = [...initialTransactions];
  final List<Account> _accounts = [...initialAccounts];
  late ThemeMode _currentThemeMode;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _signOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(
          toggleTheme: widget.toggleTheme,
          currentThemeMode: _currentThemeMode,
        ),
      ),
      (route) => false,
    );
  }

  @override
  void initState() {
    super.initState();
    _currentThemeMode = widget.initialThemeMode;
    // Garante que as transações estejam ordenadas por data mais recente
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  void _handleThemeChange(ThemeMode themeMode) {
    setState(() {
      _currentThemeMode = themeMode;
    });
    widget.toggleTheme(themeMode);
  }
  
  // Função atualizada para adicionar transação usando o novo modelo
  void _addTransaction({required String description, required String amount, required String type, required String category, required String accountId}) {
    if (description.isEmpty || amount.isEmpty || category.isEmpty || accountId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, preencha todos os campos.'), backgroundColor: Colors.orange));
      return;
    }

    final double? parsedAmount = double.tryParse(amount.replaceAll(',', '.'));
    if (parsedAmount == null || parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Valor inválido.'), backgroundColor: Colors.redAccent));
      return;
    }

    // O valor final é negativo para despesas
    final finalAmount = type == 'expense' ? -parsedAmount.abs() : parsedAmount.abs();

    setState(() {
      // 1. Adicionar a nova transação
      _transactions.insert(0, Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        description: description,
        amount: finalAmount,
        date: DateTime.now(),
        category: category,
        accountId: accountId,
        type: type,
      ));

      // 2. Atualizar o saldo da conta
      final accountIndex = _accounts.indexWhere((a) => a.id == accountId);
      if (accountIndex != -1) {
        final currentAccount = _accounts[accountIndex];
        // Criamos uma nova instância de Account com o novo saldo (imutabilidade)
        _accounts[accountIndex] = Account(
          id: currentAccount.id,
          name: currentAccount.name,
          type: currentAccount.type,
          balance: currentAccount.balance + finalAmount, // Soma (ou subtrai)
          icon: currentAccount.icon,
          color: currentAccount.color,
        );
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Transação "$description" salva!'), backgroundColor: primaryGreen));
  }

  // Mapa de categorias disponíveis para o BottomSheet e para o gráfico
  final Map<String, IconData> _categories = {
    'Salário': Icons.work,
    'Investimentos': Icons.trending_up,
    'Moradia': Icons.home,
    'Alimentação': Icons.restaurant,
    'Transporte': Icons.directions_car,
    'Saúde': Icons.local_hospital,
    'Educação': Icons.school,
    'Lazer': Icons.movie,
    'Outros': Icons.more_horiz,
  };

  @override
  Widget build(BuildContext context) {
    // Lista de páginas
    final List<Widget> pages = [
      HomePage(
        transactions: _transactions,
        onAddTransaction: _showAddTransactionSheet,
        totalBalance: _accounts.fold(0.0, (sum, acc) => sum + acc.balance),
      ),
      ReportsScreen(transactions: _transactions),
      // NOVO: WalletScreen no índice 2
      WalletScreen(
        accounts: _accounts,
        transactions: _transactions,
        categories: _categories,
        onAddTransaction: _showAddTransactionSheet,
        onTransfer: _performTransfer,
        // Passa a função para o WalletScreen poder chamar o showTransferSheet
        showTransferSheet: _showTransferSheet, 
      ), 
      SettingsScreen(
        toggleTheme: _handleThemeChange,
        currentThemeMode: _currentThemeMode,
        onSignOut: _signOut,
      ),
    ];
    
    // Define a cor de fundo do BottomAppBar para se adaptar ao tema
    final Color barColor = Theme.of(context).brightness == Brightness.dark ? darkBlue : Colors.white;
    final Color iconColor = Theme.of(context).brightness == Brightness.dark ? lightGray : Colors.grey[600]!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 2 ? 'Minha Carteira' : 'MiPoupe', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Botão de busca/filtro só aparece na Carteira
          if (_selectedIndex == 2) 
            IconButton(
              onPressed: () => _showFilterSheet(context, _transactions, _categories), 
              icon: const Icon(Icons.filter_list_rounded)
            )
          else 
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          
          IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTransactionSheet, 
        backgroundColor: secondaryBlue,
        child: const Icon(Icons.add, color: Colors.white,),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: barColor, // Cor de fundo da barra de navegação
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(icon: Icon(Icons.home, color: _selectedIndex == 0 ? secondaryBlue : iconColor), onPressed: () => _onItemTapped(0)),
            IconButton(icon: Icon(Icons.bar_chart, color: _selectedIndex == 1 ? secondaryBlue : iconColor), onPressed: () => _onItemTapped(1)),
            const SizedBox(width: 40),
            IconButton(icon: Icon(Icons.account_balance_wallet_outlined, color: _selectedIndex == 2 ? secondaryBlue : iconColor), onPressed: () => _onItemTapped(2)),
            IconButton(icon: Icon(Icons.settings_outlined, color: _selectedIndex == 3 ? secondaryBlue : iconColor), onPressed: () => _onItemTapped(3)), 
          ],
        ),
      ),
    );
  }
  
  // Função para simular a transferência entre contas
  void _performTransfer({required String fromAccountId, required String toAccountId, required double amount}) {
    if (fromAccountId == toAccountId) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não é possível transferir para a mesma conta.'), backgroundColor: Colors.orange));
      return;
    }
    
    // Encontra o nome da conta de destino antes de atualizar os saldos
    final toAccountName = _accounts.firstWhereOrNull((a) => a.id == toAccountId)?.name ?? 'Conta Desconhecida';
    final fromAccountName = _accounts.firstWhereOrNull((a) => a.id == fromAccountId)?.name ?? 'Conta Desconhecida';

    setState(() {
      // 1. Debita da conta de origem
      final fromAccountIndex = _accounts.indexWhere((a) => a.id == fromAccountId);
      if (fromAccountIndex != -1) {
        final currentAccount = _accounts[fromAccountIndex];
        // Verifica se há saldo suficiente (simulação simples)
        if (currentAccount.balance >= amount) {
          _accounts[fromAccountIndex] = Account(
            id: currentAccount.id,
            name: currentAccount.name,
            type: currentAccount.type,
            balance: currentAccount.balance - amount,
            icon: currentAccount.icon,
            color: currentAccount.color,
          );
          
          // 2. Credita na conta de destino (Só credita se o débito foi bem sucedido)
          final toAccountIndex = _accounts.indexWhere((a) => a.id == toAccountId);
          if (toAccountIndex != -1) {
            final currentAccount = _accounts[toAccountIndex];
            _accounts[toAccountIndex] = Account(
              id: currentAccount.id,
              name: currentAccount.name,
              type: currentAccount.type,
              balance: currentAccount.balance + amount,
              icon: currentAccount.icon,
              color: currentAccount.color,
            );
          }
          
          // 3. Adiciona transações de transferência (saída e entrada)
          
          // Transação de Saída
          _transactions.insert(0, Transaction(
            id: 'out-${DateTime.now().millisecondsSinceEpoch}',
            description: 'Transferência p/ $toAccountName',
            amount: -amount,
            date: DateTime.now(),
            category: 'Transferência',
            accountId: fromAccountId,
            type: 'expense',
          ));
          
          // Transação de Entrada (com um pequeno delay simulado para IDs únicos)
          _transactions.insert(0, Transaction(
            id: 'in-${DateTime.now().millisecondsSinceEpoch + 1}',
            description: 'Transferência de $fromAccountName',
            amount: amount,
            date: DateTime.now().add(const Duration(milliseconds: 1)),
            category: 'Transferência',
            accountId: toAccountId,
            type: 'income',
          ));
          
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Transferência de ${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(amount)} realizada com sucesso!'), backgroundColor: primaryGreen));

        } else {
          // Saldo insuficiente
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saldo insuficiente na conta de origem.'), backgroundColor: Colors.redAccent));
          return; 
        }
      }
    });
  }


  // Função unificada para mostrar o BottomSheet de Adicionar Transação
  void _showAddTransactionSheet({String initialType = 'expense'}) {
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();
    String transactionType = initialType;
    String? selectedCategory;
    String? selectedAccountId = _accounts.first.id; // Seleciona a primeira conta como padrão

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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Adicionar Transação', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Tipo de Transação (Receita/Despesa)
                  SegmentedButton<String>(
                    style: SegmentedButton.styleFrom(
                      foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: transactionType == 'expense' ? Colors.redAccent : primaryGreen,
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
                  const SizedBox(height: 16),

                  TextField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Descrição', prefixIcon: Icon(Icons.label_outline))),
                  const SizedBox(height: 16),
                  TextField(controller: amountController, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor (R\$)', prefixText: "R\$ ")),
                  const SizedBox(height: 16),
                  
                  // Seletor de Categoria
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.category_outlined)),
                    initialValue: selectedCategory,
                    items: _categories.keys.map((String category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() => selectedCategory = newValue);
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Seletor de Conta
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Conta', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                    initialValue: selectedAccountId,
                    items: _accounts.map((Account account) {
                      return DropdownMenuItem<String>(
                        value: account.id,
                        child: Row(
                          children: [
                            Icon(account.icon, size: 20, color: account.color),
                            const SizedBox(width: 8),
                            Text(account.name),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() => selectedAccountId = newValue);
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (selectedCategory == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, selecione uma categoria.'), backgroundColor: Colors.orange));
                        return;
                      }
                      _addTransaction(
                        description: descriptionController.text,
                        amount: amountController.text,
                        type: transactionType,
                        category: selectedCategory!,
                        accountId: selectedAccountId!,
                      );
                      Navigator.pop(context);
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
  
  // Função para mostrar o BottomSheet de Transferência
  void _showTransferSheet() {
    final amountController = TextEditingController();
    String? fromAccountId = _accounts.first.id;
    String? toAccountId = _accounts.length > 1 ? _accounts[1].id : null;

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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Realizar Transferência', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  
                  // Seletor de Conta de Origem
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'De (Conta de Origem)', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                    initialValue: fromAccountId,
                    items: _accounts.map((Account account) {
                      return DropdownMenuItem<String>(
                        value: account.id,
                        child: Text(account.name),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() => fromAccountId = newValue);
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Seletor de Conta de Destino
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Para (Conta de Destino)', prefixIcon: Icon(Icons.swap_horiz_rounded)),
                    initialValue: toAccountId,
                    items: _accounts.map((Account account) {
                      return DropdownMenuItem<String>(
                        value: account.id,
                        child: Text(account.name),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setModalState(() => toAccountId = newValue);
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(controller: amountController, keyboardType: TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Valor da Transferência (R\$)', prefixText: "R\$ ")),
                  
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      final double? amount = double.tryParse(amountController.text.replaceAll(',', '.'));
                      if (amount == null || amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Valor inválido.'), backgroundColor: Colors.redAccent));
                        return;
                      }
                      
                      if (fromAccountId == null || toAccountId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione as contas.'), backgroundColor: Colors.orange));
                        return;
                      }
                      
                      _performTransfer(fromAccountId: fromAccountId!, toAccountId: toAccountId!, amount: amount);
                      Navigator.pop(context);
                    },
                    child: const Text('Confirmar Transferência'),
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
  
  // Função para mostrar o BottomSheet de Filtragem
  void _showFilterSheet(BuildContext context, List<Transaction> allTransactions, Map<String, IconData> categories) {
    // Implementação da busca e filtro
    // NOTE: A implementação real de filtragem e exibição em uma tela separada
    // ou no próprio WalletScreen seria mais robusta, mas aqui faremos uma simulação simples.
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 20, right: 20),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Buscar e Filtrar Transações', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const TextField(decoration: InputDecoration(labelText: 'Buscar por Descrição', prefixIcon: Icon(Icons.search))),
                const SizedBox(height: 16),
                const Text('Opções de Filtro', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                
                // Dropdown de Categoria (simulado)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Filtrar por Categoria'),
                  items: categories.keys.map((String category) {
                    return DropdownMenuItem<String>(value: category, child: Text(category));
                  }).toList(),
                  onChanged: (String? newValue) {},
                ),
                const SizedBox(height: 16),
                
                // Dropdown de Data (simulado)
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Filtrar por Período'),
                  items: ['Últimos 7 dias', 'Último mês', 'Últimos 3 meses'].map((String period) {
                    return DropdownMenuItem<String>(value: period, child: Text(period));
                  }).toList(),
                  onChanged: (String? newValue) {},
                ),
                
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Filtros aplicados (simulação)!'), backgroundColor: secondaryBlue));
                  },
                  child: const Text('Aplicar Filtros'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- Componente comum para exibir saldo ---
class BalanceDisplay extends StatelessWidget {
  final double balance;
  final bool isVisible;
  final Function() onToggleVisibility;
  final String title;

  const BalanceDisplay({
    super.key,
    required this.balance,
    required this.isVisible,
    required this.onToggleVisibility,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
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
            color: darkBlue.withValues(alpha: 0.3),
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
              Text(title, style: const TextStyle(color: lightGray, fontSize: 18)),
              IconButton(
                icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility, color: lightGray),
                onPressed: onToggleVisibility,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            isVisible ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(balance) : 'R\$ --,--',
            style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}


// --- Tela Principal (Conteúdo da Home) ---
class HomePage extends StatefulWidget {
  // Alterado para usar o modelo Transaction
  final List<Transaction> transactions; 
  final Function({String initialType}) onAddTransaction;
  final double totalBalance;

  const HomePage({super.key, required this.transactions, required this.onAddTransaction, required this.totalBalance});

  // Função estática para construir a lista de transações (reutilizada)
  static Widget buildTransactionsList(BuildContext context, List<Transaction> transactions) {
    // Função local para mostrar detalhes da transação
    void showTransactionDetails(BuildContext context, Transaction transaction) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        builder: (context) {
          final Account? account = initialAccounts.firstWhereOrNull((a) => a.id == transaction.accountId);
          
          // Widget auxiliar para exibir detalhes
          Widget buildDetailRow(BuildContext context, String title, String value, IconData icon, {Color? color}) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: color ?? Theme.of(context).primaryColor, size: 20),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 100,
                    child: Text(title, style: Theme.of(context).textTheme.bodySmall),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(fontWeight: FontWeight.w600, color: color ?? Theme.of(context).textTheme.bodyLarge?.color),
                      textAlign: TextAlign.end,
                    ),
                  ),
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
                Text(
                  'Detalhes da Transação',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                ),
                const Divider(),
                buildDetailRow(context, 'Descrição', transaction.description, Icons.description),
                buildDetailRow(
                  context, 
                  'Valor', 
                  NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(transaction.amount.abs()), 
                  transaction.amount >= 0 ? Icons.add_circle_outline : Icons.remove_circle_outline,
                  color: transaction.amount >= 0 ? primaryGreen : Colors.redAccent,
                ),
                buildDetailRow(context, 'Tipo', transaction.amount >= 0 ? 'Receita' : 'Despesa', Icons.swap_vert),
                buildDetailRow(context, 'Categoria', transaction.category, Icons.category),
                buildDetailRow(context, 'Conta', account?.name ?? 'Não Encontrada', Icons.account_balance_wallet_outlined),
                buildDetailRow(context, 'Data', DateFormat('dd/MM/yyyy - HH:mm').format(transaction.date), Icons.calendar_today),
                
                const SizedBox(height: 20),
                // Botão para simular a edição/exclusão (Funcionalidade Extra)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Simular ação de exclusão
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transação excluída (Simulação)'), backgroundColor: Colors.redAccent));
                      },
                      child: const Text('Excluir', style: TextStyle(color: Colors.redAccent)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Simular ação de edição
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transação pronta para edição (Simulação)'), backgroundColor: secondaryBlue));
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
    
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];
          final double amount = transaction.amount;
          final bool isIncome = amount >= 0;
          final String formattedDate = DateFormat('dd/MM/yyyy').format(transaction.date);

          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isIncome ? primaryGreen.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
              child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward, color: isIncome ? primaryGreen : Colors.red),
            ),
            title: Text(transaction.description, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(formattedDate),
            trailing: Text(
              NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(amount.abs()),
              style: TextStyle(color: isIncome ? primaryGreen : Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            onTap: () => showTransactionDetails(context, transaction), // Detalhes ao clicar
          );
        },
        separatorBuilder: (context, index) => Divider(height: 1, indent: 16, endIndent: 16, color: Theme.of(context).dividerColor),
      ),
    );
  }
  
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isBalanceVisible = true;

  @override
  Widget build(BuildContext context) {
    // Reutiliza o BalanceDisplay
    final balanceCard = BalanceDisplay(
      balance: widget.totalBalance,
      isVisible: _isBalanceVisible,
      onToggleVisibility: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
      title: 'Saldo Atual',
    );
    
    return widget.transactions.isEmpty
        ? _buildEmptyState(balanceCard)
        : ListView(
            padding: const EdgeInsets.fromLTRB(16,0,16,16),
            children: [
              balanceCard,
              const SizedBox(height: 24),
              _buildActionButtons(),
              const SizedBox(height: 24),
              const Text('Transações Recentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              // Exibe apenas as 5 transações mais recentes, usando o método estático
              HomePage.buildTransactionsList(context, widget.transactions.take(5).toList()), 
            ],
          );
  }

  Widget _buildEmptyState(Widget balanceCard) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16,0,16,16),
      children: [
        balanceCard,
        const SizedBox(height: 24),
        _buildActionButtons(),
        const SizedBox(height: 24),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Nenhuma transação encontrada.\nAdicione uma nova no botão '+' abaixo!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => widget.onAddTransaction(initialType: 'income'),
            icon: const Icon(Icons.arrow_downward),
            label: const Text('Receita'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGreen.withValues(alpha: 0.1),
              foregroundColor: primaryGreen,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => widget.onAddTransaction(initialType: 'expense'),
            icon: const Icon(Icons.arrow_upward),
            label: const Text('Despesa'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
              foregroundColor: Colors.redAccent,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}

// --- TELA DE CARTEIRA (WalletScreen) ---
class WalletScreen extends StatefulWidget {
  final List<Account> accounts;
  final List<Transaction> transactions;
  final Map<String, IconData> categories;
  final Function({String initialType}) onAddTransaction;
  final Function({required String fromAccountId, required String toAccountId, required double amount}) onTransfer;
  final VoidCallback showTransferSheet; // Novo callback para transferências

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
  // Agora calcula o saldo geral com base nas contas ATUAIS
  late double totalBalance = widget.accounts.fold(0.0, (sum, acc) => sum + acc.balance);

  // Armazena o ID da conta expandida para ver as transações
  String? _expandedAccountId;

  // Mapa de cores para o gráfico de pizza (garantindo consistência)
  final Map<String, Color> _chartColors = {
    'Alimentação': Colors.red,
    'Moradia': Colors.orange,
    'Transporte': Colors.yellow,
    'Saúde': Colors.blue,
    'Lazer': Colors.purple,
    'Salário': primaryGreen,
    'Investimentos': secondaryBlue,
    'Outros': Colors.grey,
    'Transferência': Colors.teal,
  };
  
  // Atualiza o saldo total sempre que a lista de contas mudar
  @override
  void didUpdateWidget(covariant WalletScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.accounts != oldWidget.accounts) {
      totalBalance = widget.accounts.fold(0.0, (sum, acc) => sum + acc.balance);
    }
  }


  @override
  Widget build(BuildContext context) {
    // 1. Saldo Geral
    final balanceCard = BalanceDisplay(
      balance: totalBalance,
      isVisible: _isBalanceVisible,
      onToggleVisibility: () => setState(() => _isBalanceVisible = !_isBalanceVisible),
      title: 'Saldo Geral da Carteira',
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80), // Padding inferior para o FAB
      children: [
        balanceCard,
        const SizedBox(height: 24),

        // 4. Transferências e Pagamentos (Botões Rápidos)
        _buildQuickActions(),
        const SizedBox(height: 24),

        // 2. Contas Individuais
        const Text('Contas Individuais', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildAccountList(),
        const SizedBox(height: 24),

        // 5. Resumo por Categoria (Gráfico)
        const Text('Resumo de Despesas por Categoria', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildCategorySummary(),
        const SizedBox(height: 24),

        // 3. Movimentações Recentes (Filtro simples: Transações dos últimos 30 dias)
        const Text('Movimentações Recentes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildRecentTransactions(),
        const SizedBox(height: 24),
        
        // Histórico de Transferências Recentes
        const Text('Histórico de Transferências (Simulação)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildTransferHistory(),
        const SizedBox(height: 24),
        
        // Pagamentos Futuros (Simulação)
        const Text('Pagamentos Futuros (Simulação)', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildScheduledPayments(),
      ],
    );
  }

  // --- 2. Contas Individuais (Lista de Contas) ---
  Widget _buildAccountList() {
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: widget.accounts.map((account) => _buildAccountTile(account)).toList(),
      ),
    );
  }
  
  Widget _buildAccountTile(Account account) {
    final bool isExpanded = _expandedAccountId == account.id;
    final transactionsForAccount = widget.transactions.where((t) => t.accountId == account.id).toList();

    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          leading: Icon(account.icon, color: account.color, size: 30),
          title: Text(account.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(account.type.capitalize()),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isBalanceVisible 
                    ? NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(account.balance) 
                    : 'R\$ --,--',
                style: TextStyle(color: account.color, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Icon(isExpanded ? Icons.expand_less : Icons.expand_more, color: Theme.of(context).primaryColor),
            ],
          ),
          onTap: () {
            setState(() {
              _expandedAccountId = isExpanded ? null : account.id;
            });
          },
        ),
        // Conteúdo Expansível (Transações da Conta)
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
            child: transactionsForAccount.isEmpty
                ? const Text('Nenhuma transação recente nesta conta.', style: TextStyle(fontStyle: FontStyle.italic))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Últimas Transações:', style: TextStyle(fontWeight: FontWeight.bold)),
                      // Reutiliza o construtor de linha simples
                      ...transactionsForAccount.take(3).map((t) => _buildTransactionLine(context, t)),
                      if (transactionsForAccount.length > 3)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextButton(
                            onPressed: () {
                              // Simular navegação para a tela de extrato completo da conta
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Navegando para o Extrato Completo de ${account.name} (Simulação)'), backgroundColor: secondaryBlue));
                            },
                            child: const Text('Ver todas as transações'),
                          ),
                        ),
                    ],
                  ),
          ),
        
        // Adiciona um divisor, exceto após a última conta e se não estiver expandida
        if (widget.accounts.indexOf(account) < widget.accounts.length - 1 || isExpanded)
          Divider(height: 1, indent: 16, endIndent: 16, color: Theme.of(context).dividerColor),
      ],
    );
  }
  
  // Linha de transação simples para o detalhe da conta
  Widget _buildTransactionLine(BuildContext context, Transaction transaction) {
    final bool isIncome = transaction.amount >= 0;
    final Color amountColor = isIncome ? primaryGreen : Colors.redAccent;
    final String formattedAmount = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(transaction.amount.abs());
    final String formattedDate = DateFormat('dd MMM').format(transaction.date);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text('${transaction.description} (${transaction.category})', overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          Text(formattedDate, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(width: 8),
          Text(isIncome ? '+$formattedAmount' : '-$formattedAmount', style: TextStyle(color: amountColor, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }


  // --- 3. Movimentações Recentes (Lista de Transações) ---
  Widget _buildRecentTransactions() {
    final recentTransactions = widget.transactions.where((t) => 
      t.date.isAfter(DateTime.now().subtract(const Duration(days: 30))) && t.category != 'Transferência'
    ).toList();
    
    // Chama o método estático `buildTransactionsList` da classe `HomePage`
    return HomePage.buildTransactionsList(context, recentTransactions); 
  }
  
  // --- 4. Transferências e Pagamentos (Ações Rápidas) ---
  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          context, 
          icon: Icons.swap_horiz_rounded, 
          label: 'Transferir', 
          onTap: widget.showTransferSheet, 
          color: secondaryBlue,
        ),
        _buildActionButton(
          context, 
          icon: Icons.payments_outlined, 
          label: 'Pagamento', 
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Agendar Pagamento (Simulação)'), backgroundColor: Colors.redAccent)),
          color: Colors.redAccent,
        ),
        _buildActionButton(
          context, 
          icon: Icons.add_circle_outline, 
          label: 'Nova Transação', 
          onTap: () => widget.onAddTransaction(),
          color: primaryGreen,
        ),
      ],
    );
  }
  
  // Widget auxiliar para botões de ação
  Widget _buildActionButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, required Color color}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
  
  // Histórico de Transferências Recentes
  Widget _buildTransferHistory() {
    final transferTransactions = widget.transactions.where((t) => t.category == 'Transferência' && t.amount < 0).take(3).toList(); // Pega apenas a saída de cada transferência
    
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: transferTransactions.isEmpty
        ? Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Nenhuma transferência recente.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color)),
          )
        : Column(
            children: transferTransactions.map((t) {
              final String formattedDate = DateFormat('dd/MM').format(t.date);
              return ListTile(
                leading: const Icon(Icons.compare_arrows_rounded, color: secondaryBlue),
                title: Text(t.description),
                subtitle: Text('Em $formattedDate'),
                trailing: Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(t.amount.abs()), style: const TextStyle(color: secondaryBlue, fontWeight: FontWeight.bold)),
              );
            }).toList(),
          ),
    );
  }
  
  // Pagamentos Futuros Agendados (Simulação)
  Widget _buildScheduledPayments() {
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          _buildScheduledPaymentTile('Aluguel', -1600.00, DateTime.now().add(const Duration(days: 15)), Icons.home),
          Divider(height: 1, indent: 16, endIndent: 16, color: Theme.of(context).dividerColor),
          _buildScheduledPaymentTile('Internet', -120.00, DateTime.now().add(const Duration(days: 20)), Icons.wifi),
        ],
      ),
    );
  }
  
  Widget _buildScheduledPaymentTile(String description, double amount, DateTime date, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.orange),
      title: Text('$description (${DateFormat('dd/MM').format(date)})'),
      subtitle: Text('Agendado'),
      trailing: Text(NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(amount.abs()), style: TextStyle(color: Colors.orange.withValues(alpha: 1.0), fontWeight: FontWeight.bold)),
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Detalhes de Pagamento Agendado para $description (Simulação)'), backgroundColor: Colors.orange)),
    );
  }

  // --- 5. Resumo por Categoria (Gráfico de Pizza) ---
  Widget _buildCategorySummary() {
    // Filtra apenas despesas (valores negativos) e exclui 'Transferência'
    final expenseTransactions = widget.transactions.where((t) => t.amount < 0 && t.category != 'Transferência').toList();

    if (expenseTransactions.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Theme.of(context).cardColor,
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: Text('Nenhuma despesa para exibir no gráfico.', style: TextStyle(fontStyle: FontStyle.italic))),
        ),
      );
    }
    
    // Agrupa e soma os valores por categoria
    final Map<String, double> categoryTotals = expenseTransactions.groupFoldBy<String, double>(
      (t) => t.category,
      (previous, t) => (previous ?? 0.0) + t.amount.abs(),
    );

    final double totalExpenses = categoryTotals.values.fold(0.0, (sum, val) => sum + val);

    // Corrigido: primeiro ordena, depois mapeia para PieChartSectionData
    final entries = categoryTotals.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value)); // Ordena por maior valor
    final List<PieChartSectionData> sections = entries.mapIndexed((index, entry) {
      final isTouched = index == 0; // Simula que o maior está 'tocado'
      final double radius = isTouched ? 80 : 70;
      final double fontSize = isTouched ? 16 : 12;
      final Color color = _chartColors[entry.key] ?? Colors.grey;
      final double percentage = (entry.value / totalExpenses) * 100;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: radius,
        titleStyle: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [Shadow(color: almostBlack, blurRadius: 2)],
        ),
        badgeWidget: isTouched ? Text(entry.key, style: TextStyle(fontWeight: FontWeight.bold, color: color)) : null,
        badgePositionPercentageOffset: 1.0,
      );
    }).toList();


    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Theme.of(context).cardColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                  startDegreeOffset: 270,
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLegend(categoryTotals, totalExpenses),
          ],
        ),
      ),
    );
  }
  
  // Legenda para o gráfico
  Widget _buildLegend(Map<String, double> categoryTotals, double totalExpenses) {
    return Column(
      children: categoryTotals.entries.toList().map((entry) {
        final percentage = (entry.value / totalExpenses) * 100;
        final color = _chartColors[entry.key] ?? Colors.grey;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
              const Spacer(),
              Text(
                '${NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$ ').format(entry.value)} (${percentage.toStringAsFixed(1)}%)',
                style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// --- Extensão para facilitar a capitalização de strings ---
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}


// --- Tela de Relatórios ---
class ReportsScreen extends StatefulWidget {
  final List<Transaction> transactions;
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
    // Filtra transações pelo mês e ano selecionados, excluindo transferências
    final monthlyTransactions = widget.transactions.where((t) => 
      (t.date).month == _selectedMonth && 
      (t.date).year == _selectedYear &&
      t.category != 'Transferência'
    ).toList();
    
    final double totalIncome = monthlyTransactions.where((t) => t.type == 'income').fold(0.0, (sum, item) => sum + item.amount);
    final double totalExpenses = monthlyTransactions.where((t) => t.type == 'expense').fold(0.0, (sum, item) => sum + item.amount);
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
                style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color),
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
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedMonth,
          isExpanded: true,
          icon: Icon(Icons.calendar_today_outlined, color: Theme.of(context).primaryColor),
          items: List.generate(12, (index) {
            return DropdownMenuItem<int>(
              value: index + 1,
              child: Text(
                _getMonthName(index + 1).capitalize(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color)),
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

// --- Tela de Configurações (StatefulWidget) ---
class SettingsScreen extends StatefulWidget {
  final Function(ThemeMode) toggleTheme;
  final ThemeMode currentThemeMode;
  final VoidCallback onSignOut;

  const SettingsScreen({
    super.key,
    required this.toggleTheme,
    required this.currentThemeMode,
    required this.onSignOut,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Estado local para o switch de notificações
  bool _notificationsEnabled = true;
  
  // Função para simular o pop-up de configurações de segurança
  void _showSecurityOptionsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Configurações de Segurança'),
          content: const Text('Aqui você pode redefinir sua senha ou configurar biometria.\n(Funcionalidade simulada para demonstração).'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Entendi', style: TextStyle(color: Theme.of(context).primaryColor)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Acessa o modo de tema atual através do widget.
    final bool isDarkMode = widget.currentThemeMode == ThemeMode.dark;
    final Color primaryColor = Theme.of(context).primaryColor;
    
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          'Configurações',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
  Divider(color: primaryColor.withValues(alpha: 0.5)),
        
        // --- Opção de Modo Escuro ---
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode, color: primaryColor),
          title: const Text('Modo Escuro'),
          subtitle: Text('Tema atual: ${isDarkMode ? 'Escuro' : 'Claro'}'), 
          trailing: Switch(
            // O valor do Switch sempre reflete o estado global atual
            value: isDarkMode,
            onChanged: (bool value) {
              // Chama a função global, que reconstrói toda a MaterialApp, atualizando o tema.
              widget.toggleTheme(value ? ThemeMode.dark : ThemeMode.light);
            },
          ),
        ),
  Divider(color: primaryColor.withValues(alpha: 0.5)),

        // --- Opção de Notificações (Funcional) ---
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.notifications_active_outlined, color: primaryColor),
          title: const Text('Notificações'),
          subtitle: Text(_notificationsEnabled ? 'Ativas' : 'Desativadas'),
          trailing: Switch(
            value: _notificationsEnabled, 
            onChanged: (bool value) {
              setState(() {
                _notificationsEnabled = value;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notificações ${value ? 'Ativadas' : 'Desativadas'}')),
              );
            },
          ),
        ),
  Divider(color: primaryColor.withValues(alpha: 0.5)),

        // --- Opção de Senha e Segurança (Funcional - Simulação) ---
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.security, color: primaryColor),
          title: const Text('Segurança e Acesso'),
          subtitle: const Text('Mudar senha ou configurar biometria'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _showSecurityOptionsDialog, // Mostra o diálogo de simulação
        ),
  Divider(color: primaryColor.withValues(alpha: 0.5)),

        // --- Opção de Sair da Conta (Funcional) ---
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sair da Conta'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          ),
        ),
      ],
    );
  }
}