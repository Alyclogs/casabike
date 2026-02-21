import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:taller/models/providers/image_provider.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/views/components/utils.dart';
import 'package:taller/controllers/chat_controller.dart';
//import 'package:taller/controllers/preferences_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_tts/flutter_tts.dart';

class ChatPage extends StatefulWidget {
  final String? chatId;
  const ChatPage({super.key, this.chatId});

  @override
  State<ChatPage> createState() => ChatPageState();
}

class ChatPageState extends State<ChatPage> {
  late List<types.Message> messages = [];
  final types.User authorUser =
  UsuarioProvider.instance.usuarioActual.toUserType();
  late final ChatController controller;
  late final types.User aiUser;
  final aiThinkingMessageId = "m-eae11cc8-0f66-4c82-ab1e-f5484a324390";
  String respuestaIa = "";
  bool isLoading = true;
  bool isThinking = false;
  bool isSpeaking = false;

  //final UserPreferences preferences = UserPreferences.instance;
  final List<String> unsentMessages = [];
  final Map<String, List<String>> messagesWithOptions = {};
  FlutterTts tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    controller = ChatController();
    aiUser = controller.aiUser;
    _initChat();
  }

  @override
  void dispose() {
    super.dispose();
    tts.stop();
  }

  void _initChat() async {
    setState(() {
      controller.chatId = widget.chatId ?? controller.createNewChatId();
      //controller.chatId = "c-4b967797-d11b-4003-aff6-95e2e984c217";
      //chatId de prueba = c-6984aaab-7ba6-4fb6-905a-5004201381ff
      //chatId de prueba imagenes = c-55f5e01b-fe95-496a-be5e-0c8147fc90e3
    });
    await tts.setEngine('com.google.android.tts');
    await tts.setLanguage('es-US');
    await tts.awaitSpeakCompletion(true);
    await _loadMessages();
  }

  Future<void> _loadMessages() async {
    final messagesList = await controller.loadMessages();
    for (var m in messagesList) {
      addMessage(m);
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget onLoadingWidget() {
    return Center(child: CircularProgressIndicator());
  }

  void addMessage(types.Message message) {
    if (mounted) {
      setState(() {
        messages.insert(0, message);
      });
    }
  }

  void handleSendPressed(types.PartialText message) {
    final int fecha = DateTime.now().millisecondsSinceEpoch;
    final String uniqueId = controller.createNewMessageId();
    final textMessage = types.TextMessage(
      author: authorUser,
      createdAt: fecha,
      id: uniqueId,
      text: message.text,
    );
    addMessage(textMessage);
    setState(() {
      isThinking = true;
    });
    addAiThinkingMessage();
    controller.sendMessageToAi(
      textMessage,
          (aiResponse) {
        setState(() {
          respuestaIa = aiResponse;
        });
         addAiMessage();
          },
          (error) {
        removeAiThinkingMessage(error);
        addUnsentMessage(textMessage.id);
      },
    );
  }

  void _handleImageSelection() async {
    final result = await ImagePicker().pickImage(
      imageQuality: 70,
      maxWidth: 1440,
      source: ImageSource.gallery,
    );

    if (result != null) {
      final bytes = await result.readAsBytes();
      final image = await decodeImageFromList(bytes);
      final messageId = controller.createNewMessageId();

      final url = await CloudinaryProvider.instance.uploadImage(
        File(result.path),
        'user_uploads/${authorUser.id}',
        messageId,
      );

      if (url != null) {
        final message = types.ImageMessage(
          author: authorUser,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          height: image.height.toDouble(),
          id: messageId,
          name: result.name,
          size: bytes.length,
          uri: url,
          width: image.width.toDouble(),
        );

        addMessage(message);
        setState(() {
          isThinking = true;
        });
        addAiThinkingMessage();
        controller.sendImageToAi(
          message,
              (aiResponse) {
            setState(() {
              respuestaIa = aiResponse;
            });
            addAiMessage();
              },
              (error) {
            removeAiThinkingMessage(error);
            addUnsentMessage(message.id);
          },
        );
        return;
      }
    }
    return showInfoDialog(
      context,
      "Error",
      "La imagen seleccionada no es válida. Por favor, intente con otra imagen",
    );
  }

  void resendMessage(types.TextMessage message) {
    if (mounted) {
      setState(() {
        unsentMessages.remove(message.id);
        if (!isThinking) isThinking = true;
      });
    }
    addAiThinkingMessage();
    controller.sendMessageToAi(
      message,
            (aiResponse) {
          setState(() {
            respuestaIa = aiResponse;
          });
          addAiMessage();
        },
          (error) {
        removeAiThinkingMessage(error);
        addUnsentMessage(message.id);
      },
    );
  }

  void addAiThinkingMessage() {
    final int fecha = DateTime.now().millisecondsSinceEpoch;
    final String uniqueId = aiThinkingMessageId;
    final textMessage = types.TextMessage(
      author: aiUser,
      createdAt: fecha,
      id: uniqueId,
      text: 'La IA está pensando...',
    );
    Future.delayed(Duration(seconds: 1), () {
      addMessage(textMessage);
    });
  }

  void removeAiThinkingMessage(Object? error) {
    if (mounted) {
      setState(() {
        messages.remove(
          messages.firstWhere(
                (msg) =>
            msg.author.id == aiUser.id && msg.id == aiThinkingMessageId,
          ),
        );
      });
    }
    showInfoDialog(
      context,
      'Error',
      'Ha ocurrido un error al enviar el mensaje a la IA, por favor, inténtelo de nuevo $error',
    );
    if (isThinking) {
      setState(() {
        isThinking = false;
      });
    }
  }

  void addUnsentMessage(String id) {
    setState(() {
      unsentMessages.add(id);
      if (isThinking) {
        isThinking = false;
      }
    });
  }

  int _currentCharIndex = 0;

  void addAiMessage() {
    if (messages.any((msg) => msg.id == aiThinkingMessageId)) {
      setState(() {
        messages.removeWhere((msg) => msg.id == aiThinkingMessageId);
      });
    }

    final aiMessageId = controller.createNewMessageId();
    _processMessageCommand(aiMessageId);

    final message = types.TextMessage(
      author: aiUser,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: aiMessageId,
      text: respuestaIa,
    );

    setState(() {
      isThinking = false;
      messages.insert(0, message);
      _currentCharIndex = 0;
    });

    //typeAiMessage(aiResponse, aiMessageId);
  }

  void typeAiMessage(String aiResponse, String messageId) {
    if (_currentCharIndex >= aiResponse.length) {
      setState(() {
        isThinking = false;
      });
      return;
    }

    final currentMessageIndex =
    messages.indexWhere((msg) => msg.id == messageId);

    if (currentMessageIndex == -1) return;

    setState(() {
      _currentCharIndex++;
      messages[currentMessageIndex] = types.TextMessage(
        author: aiUser,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        id: messageId,
        text: aiResponse.substring(0, _currentCharIndex),
      );
    });

    Future.delayed(
      const Duration(milliseconds: 10),
          () => typeAiMessage(aiResponse, messageId),
    );
  }

  void _processMessageCommand(String messageId) {
    controller.processCommands(
      respuestaIa,
      onCommandFound: (command, result) async {
        addAiThinkingMessage();
        if (result.isEmpty) {
          setState(() {
            respuestaIa = respuestaIa.replaceAll(command, "");
          });
          return;
        }
        setState(() {
          isThinking = true;
          respuestaIa = respuestaIa.replaceAll(command, "").trim();
        });

        controller.sendSysMessageToAi(
          {
            "author": {"id": "system"},
            "text": "Información solicitada:\n$result",
          },
              (aiResponse) {
            if (aiResponse.isNotEmpty) {
              setState(() {
                respuestaIa = aiResponse;
                isThinking = false;
              });
              addAiMessage();
            }
          },
              (error) {
            isThinking = false;
            removeAiThinkingMessage(error);
            addUnsentMessage(messageId);
          },
        );
      },
      onOptionsFound:
          (command, options) => setState(() {
        respuestaIa = respuestaIa.replaceAll(command, "").trim();
        messagesWithOptions[messageId] = options;
      })
    );
  }

  void _onOptionSelected(String option, String messageId) {
    controller.sendSysMessageToAi(
      {
        "author": {"id": "system"},
        "text": "✅ Se seleccionó la opción: $option",
      },
            (aiResponse) {
          setState(() {
            respuestaIa = aiResponse;
          });
          addAiMessage();
        },
          (error) {
        removeAiThinkingMessage(error);
        addUnsentMessage(messageId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
      isLoading
          ? onLoadingWidget()
          : Chat(
        messages: messages,
        onSendPressed: handleSendPressed,
        onAttachmentPressed: _handleImageSelection,
        inputOptions: InputOptions(enabled: !isThinking),
        bubbleBuilder: _bubbleBuilder,
        user: authorUser,
        showUserAvatars: true,
        theme: DefaultChatTheme(
          sentMessageBodyTextStyle: (Theme.of(context).textTheme.bodyMedium as TextStyle).copyWith(color: Colors.white),
          receivedMessageBodyTextStyle: Theme.of(context).textTheme.bodyMedium as TextStyle,
          inputMargin: const EdgeInsets.symmetric(horizontal: 15),
          attachmentButtonIcon: Icon(Icons.camera_alt_outlined),
          sendButtonIcon: Icon(Icons.send),
          inputTextStyle: Theme.of(context).textTheme.bodyMedium as TextStyle,
          inputBorderRadius: const BorderRadius.horizontal(
            left: Radius.circular(10),
            right: Radius.circular(10),
          ),
          inputContainerDecoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey, width: 1.0),
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(10),
              right: Radius.circular(10),
            ),
          ),
          inputTextColor: Colors.black,
          receivedMessageBodyBoldTextStyle: TextStyle(fontWeight: FontWeight.bold),
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        ),
      ),
    );
  }

  Widget _bubbleBuilder(
      Widget child, {
        required message,
        required nextMessageInGroup,
      }) {
    final double messageBorderRadius = 25.0;
    final currentUserIsAuthor = authorUser.id == message.author.id;
    final roundBorder = nextMessageInGroup;
    final borderRadius =
    currentUserIsAuthor
        ? BorderRadiusDirectional.only(
      bottomEnd: Radius.circular(
        !currentUserIsAuthor || roundBorder ? messageBorderRadius : 0,
      ),
      bottomStart: Radius.circular(
        currentUserIsAuthor || roundBorder ? messageBorderRadius : 0,
      ),
      topEnd: Radius.circular(messageBorderRadius),
      topStart: Radius.circular(messageBorderRadius),
    )
        : BorderRadius.only(
      bottomLeft: Radius.circular(
        currentUserIsAuthor || roundBorder ? messageBorderRadius : 0,
      ),
      bottomRight: Radius.circular(
        !currentUserIsAuthor || roundBorder ? messageBorderRadius : 0,
      ),
      topLeft: Radius.circular(messageBorderRadius),
      topRight: Radius.circular(messageBorderRadius),
    );
    return Column(
      crossAxisAlignment:
      currentUserIsAuthor
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (message is types.TextMessage)
          Container(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              color:
              !currentUserIsAuthor
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
            ),
            child: ClipRRect(
              borderRadius: borderRadius.resolve(Directionality.of(context)),
              child: child,
            ),
          )
        else if (message is types.ImageMessage)
          Container(
            width: 225,
            height: 225,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              image: DecorationImage(
                image: NetworkImage((child as ImageMessage).message.uri),
                fit: BoxFit.cover,
              ),
            ),
          ),
        if (!currentUserIsAuthor && !isThinking && !roundBorder) ...[
          IconButton(
            onPressed:
            isSpeaking
                ? () async {
              await tts.stop().then((v) {
                if (mounted) {
                  setState(() {
                    isSpeaking = false;
                  });
                }
              });
            }
                : () async {
              if (mounted) {
                setState(() {
                  isSpeaking = true;
                });
              }
              await tts.speak(message.text).then((v) {
                if (mounted) {
                  setState(() {
                    isSpeaking = false;
                  });
                }
              });
            },
            icon: Icon(
              isSpeaking ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: Colors.black,
            ),
          ),
        ],
        if (!currentUserIsAuthor &&
            messagesWithOptions.containsKey(message.id)) ...[
          Column(
            crossAxisAlignment:
            currentUserIsAuthor
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children:
            messagesWithOptions[message.id]
                ?.map((e) => _buildOption(e, message.id))
                .toList() ??
                [],
          ),
        ],
        if (currentUserIsAuthor && unsentMessages.contains(message.id)) ...[
          Row(
            mainAxisAlignment:
            currentUserIsAuthor
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              Text(
                'Error al enviar',
                style: TextStyle(color: Colors.red, fontSize: 11),
              ),
              SizedBox(width: 5),
              IconButton(
                onPressed: () {
                  resendMessage(message);
                },
                icon: Icon(Icons.refresh_rounded, color: Colors.black),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildOption(String option, String messageId) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 3),
        child: OutlinedButton(
      onPressed: () => _onOptionSelected(option, messageId),
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        side: BorderSide(color: Theme.of(context).primaryColor, width: 2),
      ),
      child: Text(option, style: TextStyle(color: Colors.black)),
    ),
    );
  }
}