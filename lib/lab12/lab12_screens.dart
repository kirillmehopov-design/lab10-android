import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_cubit.dart';
import 'auth_state.dart';
import 'cart_bloc.dart';
import 'lab12_product.dart';

/// Entire LW12 uses its own BLoC providers so the LW11 Provider cart is intact.
class Lab12App extends StatelessWidget {
  const Lab12App({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
          BlocProvider<CartBloc>(create: (_) => CartBloc()),
        ],
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'LW12 Enterprise Auth & Cart',
          home: Lab12LoginScreen(),
        ),
      );
}

class Lab12LoginScreen extends StatefulWidget {
  const Lab12LoginScreen({super.key});

  @override
  State<Lab12LoginScreen> createState() => _Lab12LoginScreenState();
}

class _Lab12LoginScreenState extends State<Lab12LoginScreen> {
  final email = TextEditingController(text: 'student@narxoz.kz');
  final password = TextEditingController(text: '123456');
  final formKey = GlobalKey<FormState>();
  bool showPassword = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(email.text, password.text);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('LW12 · BLoC & Cubit')),
        body: BlocConsumer<AuthCubit, AuthState>(
          listenWhen: (before, after) => after is AuthSuccess || after is AuthError,
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade700,
                behavior: SnackBarBehavior.floating,
              ));
            } else if (state is AuthSuccess) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => Lab12CatalogScreen(username: state.username),
                ),
              );
            }
          },
          builder: (context, state) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(Icons.lock_person_outlined, size: 54),
                          const SizedBox(height: 12),
                          Text('Enterprise sign in',
                              style: Theme.of(context).textTheme.headlineSmall),
                          const SizedBox(height: 8),
                          const Text('Demo: student@narxoz.kz / 123456'),
                          const SizedBox(height: 20),
                          TextFormField(
                            key: const ValueKey('lab12-email'),
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || !value.contains('@')
                                    ? 'Enter a valid email'
                                    : null,
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            key: const ValueKey('lab12-password'),
                            controller: password,
                            obscureText: !showPassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: 'Show password',
                                icon: Icon(showPassword
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                                onPressed: () => setState(
                                    () => showPassword = !showPassword),
                              ),
                            ),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Enter a password'
                                : null,
                            onFieldSubmitted: (_) => submit(),
                          ),
                          const SizedBox(height: 20),
                          if (state is AuthLoading)
                            const Center(
                              child: CircularProgressIndicator(
                                  key: ValueKey('lab12-login-loading')),
                            )
                          else
                            FilledButton.icon(
                              key: const ValueKey('lab12-login'),
                              onPressed: submit,
                              icon: const Icon(Icons.login),
                              label: const Text('Login'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class Lab12CatalogScreen extends StatelessWidget {
  const Lab12CatalogScreen({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('LW12 · Product Catalog'),
          actions: [
            BlocBuilder<CartBloc, CartState>(
              builder: (context, state) => IconButton(
                tooltip: 'LW12 shopping cart',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const Lab12CartScreen()),
                ),
                icon: Badge(
                  key: const ValueKey('lab12-cart-badge'),
                  isLabelVisible: state.count > 0,
                  label: Text('${state.count}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Welcome, $username!',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 5),
            const Text('Event-driven CartBloc • Products are demo data.'),
            const SizedBox(height: 12),
            for (final item in lab12Products)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                      child: Text(item.icon,
                          style: const TextStyle(fontSize: 24))),
                  title: Text(item.name),
                  subtitle: Text('\$' + item.price.toStringAsFixed(2)),
                  trailing: FilledButton(
                    key: ValueKey('lab12-add-${item.id}'),
                    onPressed: () => context
                        .read<CartBloc>()
                        .add(AddProductEvent(item)),
                    child: const Text('Add'),
                  ),
                ),
              ),
          ],
        ),
      );
}

class Lab12CartScreen extends StatelessWidget {
  const Lab12CartScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('LW12 · Cart')),
        body: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) => Column(
            children: [
              Expanded(
                child: state.items.isEmpty
                    ? const Center(child: Text('Cart is empty'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: state.items.length,
                        itemBuilder: (_, index) {
                          final line = state.items[index];
                          return Card(
                            child: ListTile(
                              leading: Text(line.product.icon,
                                  style: const TextStyle(fontSize: 28)),
                              title: Text(line.product.name),
                              subtitle: Text(
                                  'Qty: ${line.quantity} • \$${line.subtotal.toStringAsFixed(2)}'),
                              trailing: IconButton(
                                tooltip:
                                    'Remove ${line.product.name} from cart',
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => context
                                    .read<CartBloc>()
                                    .add(RemoveProductEvent(line.product.id)),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Items: ${state.count}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 5),
                      Text(
                        'Total: \$${state.totalPrice.toStringAsFixed(2)}',
                        key: const ValueKey('lab12-cart-total'),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        key: const ValueKey('lab12-clear-cart'),
                        onPressed: state.items.isEmpty
                            ? null
                            : () => context
                                .read<CartBloc>()
                                .add(const ClearCartEvent()),
                        icon: const Icon(Icons.delete_sweep_outlined),
                        label: const Text('Clear All'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
