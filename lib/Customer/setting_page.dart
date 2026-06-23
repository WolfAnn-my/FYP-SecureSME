import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() =>
      _SettingPageState();
}

class _SettingPageState
    extends State<SettingPage> {

  bool notification = true;
  bool darkMode = false;

  Widget buildSettingTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {

    return ListTile(

      leading: Icon(

        icon,

        color:
            darkMode
                ? Colors.white
                : Colors.black,
      ),

      title: Text(

        title,

        style: TextStyle(

          color:
              darkMode
                  ? Colors.white
                  : Colors.black,
        ),
      ),

      trailing: trailing,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          darkMode
              ? Colors.black
              : Colors.white,

      appBar: AppBar(

        backgroundColor:
            darkMode
                ? Colors.black
                : null,

        title: Text(

          "Settings",

          style: TextStyle(

            color:
                darkMode
                    ? Colors.white
                    : Colors.black,
          ),
        ),

        iconTheme: IconThemeData(

          color:
              darkMode
                  ? Colors.white
                  : Colors.black,
        ),
      ),

      body: ListView(
        children: [

          // 🔔 NOTIFICATION
          buildSettingTile(

            icon: Icons.notifications,

            title: "Notifications",

            trailing: Switch(

              value: notification,

              onChanged: (value) {

                setState(() {

                  notification = value;
                });
              },
            ),
          ),

          // 🌙 DARK MODE
          buildSettingTile(

            icon: Icons.dark_mode,

            title: "Dark Mode",

            trailing: Switch(

              value: darkMode,

              onChanged: (value) {

                setState(() {

                  darkMode = value;
                });
              },
            ),
          ),

          Divider(

            color:
                darkMode
                    ? Colors.white24
                    : Colors.black12,
          ),

          // 🔒 CHANGE PASSWORD
          buildSettingTile(

            icon: Icons.lock,

            title: "Change Password",

            onTap: () {

              final oldPasswordController =
                  TextEditingController();

              final newPasswordController =
                  TextEditingController();

              showDialog(

                context: context,

                builder: (_) => AlertDialog(

                  backgroundColor:
                      darkMode
                          ? Colors.grey.shade900
                          : Colors.white,

                  title: Text(

                    "Change Password",

                    style: TextStyle(

                      color:
                          darkMode
                              ? Colors.white
                              : Colors.black,
                    ),
                  ),

                  content: Column(

                    mainAxisSize:
                        MainAxisSize.min,

                    children: [

                      // 🔒 OLD PASSWORD
                      TextField(

                        controller:
                            oldPasswordController,

                        obscureText: true,

                        style: TextStyle(

                          color:
                              darkMode
                                  ? Colors.white
                                  : Colors.black,
                        ),

                        decoration:
                            InputDecoration(

                          hintText:
                              "Old Password",

                          hintStyle: TextStyle(

                            color:
                                darkMode
                                    ? Colors.white54
                                    : Colors.grey,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // 🔑 NEW PASSWORD
                      TextField(

                        controller:
                            newPasswordController,

                        obscureText: true,

                        style: TextStyle(

                          color:
                              darkMode
                                  ? Colors.white
                                  : Colors.black,
                        ),

                        decoration:
                            InputDecoration(

                          hintText:
                              "New Password",

                          hintStyle: TextStyle(

                            color:
                                darkMode
                                    ? Colors.white54
                                    : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),

                  actions: [

                    TextButton(

                      onPressed: () {

                        Navigator.pop(
                            context);
                      },

                      child: const Text(
                        "Cancel",
                      ),
                    ),

                    ElevatedButton(

                      onPressed: () async {

                        try {

                          final user =
                              FirebaseAuth
                                  .instance
                                  .currentUser!;

                          final credential =
                              EmailAuthProvider
                                  .credential(

                            email:
                                user.email!,

                            password:
                                oldPasswordController
                                    .text
                                    .trim(),
                          );

                          // ✅ VERIFY OLD PASSWORD
                          await user
                              .reauthenticateWithCredential(
                            credential,
                          );

                          // ✅ UPDATE PASSWORD
                          await user
                              .updatePassword(

                            newPasswordController
                                .text
                                .trim(),
                          );

                          if (!mounted) {
                            return;
                          }

                          Navigator.pop(
                              context);

                          ScaffoldMessenger.of(
                                  context)
                              .showSnackBar(

                            const SnackBar(

                              content: Text(
                                "Password updated successfully",
                              ),
                            ),
                          );

                        } catch (e) {

                          ScaffoldMessenger.of(
                                  context)
                              .showSnackBar(

                            const SnackBar(

                              content: Text(
                                "Old password incorrect",
                              ),
                            ),
                          );
                        }
                      },

                      child: const Text(
                        "Update",
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ℹ ABOUT APP
          buildSettingTile(

            icon: Icons.info,

            title: "About App",

            onTap: () {

              showAboutDialog(

                context: context,

                applicationName:
                    "SME Secure Shop",

                applicationVersion:
                    "1.0",
              );
            },
          ),
        ],
      ),
    );
  }
}