import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../chat/bindings/chat_bindings.dart';
import '../../chat/screens/chat_screen.dart';
import '../controllers/peoples_controller.dart';

class PeoplesScreen extends StatelessWidget {
  const PeoplesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inject controller with currentUserId
    final controller = Get.put(PeoplesController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Peoples"),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.users.isEmpty) {
          return const Center(child: Text("No users found"));
        }

        return ListView.builder(
          itemCount: controller.users.length,
          itemBuilder: (context, index) {
            final user = controller.users[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: user["photoUrl"] != null &&
                        user["photoUrl"].toString().isNotEmpty
                    ? NetworkImage(user["photoUrl"])
                    : null,
                child: user["photoUrl"] == null ||
                        user["photoUrl"].toString().isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),
              title: Text(user["fullName"] ?? "Unknown"),
              subtitle: Text(user["email"] ?? ""),
              onTap: () {
                // Get.to(() => ChatScreen(
                //       currentUserId: currentUserId,
                //       otherUserId: user["uid"],
                //       otherUserName: user["fullName"],
                //     ));
                Get.to(
                  ChatScreen(userName: user["fullName"]),
                  binding: ChatBindings(),
                  arguments: {
                    'otherUserId': user["uid"].toString(),
                  },
                );
              },
            );
          },
        );
      }),
    );
  }
}
