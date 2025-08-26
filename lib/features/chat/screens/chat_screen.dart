import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:inter_city_mob/features/chat/controllers/chat_controller.dart';
import 'package:inter_city_mob/shared/theme/app_colors.dart';
import 'package:inter_city_mob/shared/theme/app_text_styles.dart';
import 'package:inter_city_mob/shared/theme/app_textformfield.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_spacing.dart';

class ChatScreen extends GetView<ChatController> {
  final String userName;
  const ChatScreen({
    super.key,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                onTap: () => Get.back(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back_ios_new_rounded, size: 24.sp),
                    AppSpacing.w16,
                    Text(userName,
                        style: AppTextStyles.blackSize16Medium
                            .copyWith(fontSize: 20.sp))
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.errorMessage.value != null) {
                    return Center(
                      child: Text(
                        controller.errorMessage.value!,
                        style: TextStyle(color: Colors.red, fontSize: 14.sp),
                      ),
                    );
                  }

                  if (controller.messages.isEmpty) {
                    return const Center(child: Text("No messages yet..."));
                  }

                  return ListView.builder(
                    reverse: true,
                    itemCount: controller.messages.length,
                    padding: EdgeInsets.all(8.sp),
                    itemBuilder: (context, index) {
                      final message = controller.messages[index];

                      // safe timestamp check
                      final timestamp = message['timestamp'];
                      final formattedTime = timestamp != null
                          ? DateFormat('dd MMM, hh:mm a')
                              .format((timestamp as Timestamp).toDate())
                          : "sending...";

                      final isMe =
                          message['senderId'] == controller.currentUserId;

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.symmetric(vertical: 4.sp),
                          padding: EdgeInsets.all(10.sp),
                          decoration: BoxDecoration(
                            color: isMe
                                ? AppColors.primaryDark
                                : AppColors.lightGrey,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12.r),
                              topRight: Radius.circular(12.r),
                              bottomLeft: isMe
                                  ? Radius.circular(12.r)
                                  : Radius.circular(0),
                              bottomRight: isMe
                                  ? Radius.circular(0)
                                  : Radius.circular(12.r),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message['text'] ?? '',
                                style:
                                    AppTextStyles.blackSize16Regular.copyWith(
                                  fontSize: 16.sp,
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),
                              SizedBox(height: 4.sp),
                              Text(
                                formattedTime,
                                style:
                                    AppTextStyles.blackSize16Regular.copyWith(
                                  fontSize: 10.sp,
                                  color: isMe ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              AppSpacing.h12,
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: appTextFormField(
                        controller: controller.messageController,
                        hint: "Message..."),
                  ),
                  AppSpacing.w12,
                  Obx(() => IconButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStatePropertyAll(
                              controller.isSending.value
                                  ? Colors.grey
                                  : AppColors.primaryDark),
                        ),
                        icon: Icon(
                          Icons.send_rounded,
                          color: AppColors.background,
                        ),
                        onPressed: controller.isSending.value
                            ? null
                            : controller.sendMessage,
                      ))
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
