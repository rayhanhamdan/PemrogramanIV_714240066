import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../model/contact_model.dart';
import '../../services/api_services.dart';
import '../../services/auth_manager.dart';
import '../widget/contact_card.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtl = TextEditingController();
  final _numberCtl = TextEditingController();
  final ApiServices _dataService = ApiServices();

  final String _result = '-';
  final List<ContactsModel> _contactMdl = [];
  ContactResponse? ctRes;
  bool isEdit = false;
  bool isSubmitting = false;
  String idContact = '';
  late SharedPreferences logindata;
  String username = '';
  String token = '';

  @override
  void initState() {
    super.initState();
    inital();
  }

  void inital() async {
    logindata = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      username = logindata.getString(AuthManager.usernameKey) ?? '';
      token = logindata.getString(AuthManager.tokenKey) ?? '';
    });
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _numberCtl.dispose();
    super.dispose();
  }

  Future<void> refreshContactList() async {
    final users = await _dataService.getAllContact();
    if (!mounted) return;
    setState(() {
      _contactMdl.clear();
      if (users != null) {
        _contactMdl.addAll(users.toList().reversed);
      }
    });
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama tidak boleh kosong';
    }
    if (value.trim().length < 4) {
      return 'Masukkan minimal 4 karakter';
    }
    return null;
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(value.trim())) {
      return 'Nomor HP harus berisi angka';
    }
    return null;
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Anda yakin ingin logout?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Tidak'),
            ),
            TextButton(
              onPressed: () async {
                await AuthManager.logout();
                if (!dialogContext.mounted) return;
                Navigator.pushAndRemoveUntil(
                  dialogContext,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (Route<dynamic> route) => false,
                );
              },
              child: const Text('Ya'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(String id, String nama) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Apakah Anda yakin ingin menghapus data $nama ?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final res = await _dataService.deleteContact(id);
                if (!mounted) return;
                if (res == null) {
                  displaySnackbar('Gagal menghapus data kontak.');
                  return;
                }
                setState(() {
                  ctRes = res;
                });
                await refreshContactList();
              },
              child: const Text('DELETE'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildListContact() {
    return ListView.separated(
      itemCount: _contactMdl.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8.0),
      itemBuilder: (context, index) {
        final ctList = _contactMdl[index];
        return Card(
          child: ListTile(
            title: Text(ctList.namaKontak),
            subtitle: Text(ctList.nomorHp),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  onPressed: () async {
                    final contact = await _dataService.getSingleContact(ctList.id);
                    if (!mounted) return;
                    final target = contact ?? ctList;
                    setState(() {
                      _nameCtl.text = target.namaKontak;
                      _numberCtl.text = target.nomorHp;
                      isEdit = true;
                      idContact = target.id;
                    });
                  },
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () =>
                      _showDeleteConfirmationDialog(ctList.id, ctList.namaKontak),
                  icon: const Icon(Icons.delete),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget hasilCard(BuildContext context) {
    if (ctRes == null) {
      return const SizedBox.shrink();
    }
    return ContactCard(
      ctRes: ctRes!,
      onDismissed: () {
        setState(() {
          ctRes = null;
        });
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (isSubmitting) return;

    final nama = _nameCtl.text.trim();
    final nomor = _numberCtl.text.trim();

    if (nama.isEmpty || nomor.isEmpty) {
      displaySnackbar('Semua field harus diisi');
      return;
    }

    final isValidForm = _formKey.currentState?.validate() ?? false;
    if (!isValidForm) {
      displaySnackbar('Isi form dengan benar');
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final inputModel = ContactInput(
      namaKontak: nama,
      nomorHp: nomor,
    );

    final ContactResponse? res = isEdit
        ? await _dataService.putContact(idContact, inputModel)
        : await _dataService.postContact(inputModel);

    if (!mounted) return;

    setState(() {
      isSubmitting = false;
    });

    if (res == null) {
      displaySnackbar(
        isEdit
            ? 'Gagal mengupdate data. Cek koneksi/perubahan data.'
            : 'Gagal menyimpan data. Coba lagi atau cek Debug Console.',
      );
      return;
    }

    setState(() {
      ctRes = res;
      isEdit = false;
      idContact = '';
    });
    _nameCtl.clear();
    _numberCtl.clear();
    await refreshContactList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts API'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              _showLogoutConfirmationDialog(context);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 2.0),
                color: Colors.tealAccent,
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_circle_rounded),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: Text(
                              'Login sebagai : $username',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      if (token.isNotEmpty) ...[
                        const SizedBox(height: 6.0),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.vpn_key_rounded),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(
                                'Token : $token',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _nameCtl,
                validator: _validateName,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nama',
                  suffixIcon: IconButton(
                    onPressed: _nameCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              TextFormField(
                controller: _numberCtl,
                validator: _validatePhoneNumber,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'Nomor HP',
                  suffixIcon: IconButton(
                    onPressed: _numberCtl.clear,
                    icon: const Icon(Icons.clear),
                  ),
                ),
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8.0,
                    children: [
                      ElevatedButton(
                        onPressed: isSubmitting ? null : _handleSubmit,
                        child: Text(
                          isSubmitting
                              ? 'LOADING...'
                              : (isEdit ? 'UPDATE' : 'POST'),
                        ),
                      ),
                      if (isEdit)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            _nameCtl.clear();
                            _numberCtl.clear();
                            setState(() {
                              isEdit = false;
                              idContact = '';
                            });
                          },
                          child: const Text('Cancel Update'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4.0),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await refreshContactList();
                      },
                      child: const Text('Refresh Data'),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _contactMdl.clear();
                        ctRes = null;
                        isEdit = false;
                        idContact = '';
                      });
                      _nameCtl.clear();
                      _numberCtl.clear();
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              const Text(
                'List Contact',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20.0,
                ),
              ),
              const SizedBox(height: 8.0),
              hasilCard(context),
              const SizedBox(height: 8.0),
              Expanded(
                child: _contactMdl.isEmpty ? Text(_result) : _buildListContact(),
              ),
              const SizedBox(height: 12.0),
            ],
          ),
        ),
      ),
    );
  }

  void displaySnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}