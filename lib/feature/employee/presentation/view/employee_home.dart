import 'package:firebase_sum_task/feature/employee/data/model/model.dart';
import 'package:firebase_sum_task/feature/provider/employee_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EmployeeHomePage extends StatefulWidget {
  const EmployeeHomePage({super.key});

  @override
  State<EmployeeHomePage> createState() => _EmployeeHomePageState();
}

class _EmployeeHomePageState extends State<EmployeeHomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmployeeProvider>().loadAll();
    });
  }

  Future<void> _openAddDialog() async {
    final nameCtrl = TextEditingController();
    final salaryCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text(
            'Add Employee',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: salaryCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Salary'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final salary = double.tryParse(salaryCtrl.text.trim());
                if (name.isEmpty || salary == null) return;

                await context.read<EmployeeProvider>().addEmployee(
                  name,
                  salary,
                );
                if (mounted) Navigator.pop(ctx);
              },
              child: const Text('ADD'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openUpdateDialog(EmployeeModel e) async {
    final nameCtrl = TextEditingController(text: e.name);
    final salaryCtrl = TextEditingController(text: e.salary.toString());

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text(
            'Update Employee',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: salaryCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Salary'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                
                final name = nameCtrl.text.trim();
                final salary = double.tryParse(salaryCtrl.text.trim());
                if (name.isEmpty || salary == null) return;

                await context.read<EmployeeProvider>().updateEmployee(
                  id: e.id,
                  name: name,
                  salary: salary,
                );

                if (mounted) Navigator.pop(ctx);
              },
              child: const Text('UPDATE'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(EmployeeModel e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Employee?'),
        content: Text('Delete ${e.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await context.read<EmployeeProvider>().deleteEmployee(e.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text(
          'Employees',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,color: Colors.white),
        ),
        centerTitle: true,
        
      ),
      body: Consumer<EmployeeProvider>(
        builder: (context, p, child) {
          if (p.isLoading)
            return const Center(child: CircularProgressIndicator());

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  // count 
                  'Total: ${p.stats.total}   '

                  // sum
                  'Sum: ₹${p.stats.sumSalary.toStringAsFixed(0)}   '

                  // average
                  'Avg: ₹${p.stats.avgSalary.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Divider(),

              Expanded(
                child: p.employees.isEmpty
                    ? const Center(
                        child: Text(
                          'No employees',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: p.employees.length,
                        itemBuilder: (context, i) {
                          final e = p.employees[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            elevation: 2,
                            child: ListTile(
                              title: Text(
                                e.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'Salary: ₹${e.salary}',
                                style: const TextStyle(color: Colors.black54),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blue,
                                    ),
                                    onPressed: () => _openUpdateDialog(e),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _confirmDelete(e),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: _openAddDialog,
        child: const Icon(Icons.add,color: Colors.white,),
      ),
    );
  }
}
