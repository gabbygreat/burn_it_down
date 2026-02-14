import 'package:demo/component/burn_card.dart';
import 'package:demo/route/scale_down_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ThoughtScreen extends StatefulWidget {
  const ThoughtScreen({super.key});

  @override
  State<ThoughtScreen> createState() => _ThoughtScreenState();
}

class _ThoughtScreenState extends State<ThoughtScreen> {
  late final FocusNode _focusNode;
  late final TextEditingController _textEditingController;

  @override
  void initState() {
    super.initState();
    _textEditingController = TextEditingController();
    _focusNode = FocusNode();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              Expanded(
                child: CupertinoTextField.borderless(
                  controller: _textEditingController,
                  textInputAction: TextInputAction.done,
                  focusNode: _focusNode,
                  placeholder: 'Let it out...',
                  placeholderStyle: const TextStyle(
                    color: CupertinoColors.systemGrey2,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    color: CupertinoColors.black,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ValueListenableBuilder(
                  valueListenable: _textEditingController,
                  builder: (context, text, _) {
                    return CupertinoButton.filled(
                      onPressed: text.text.isNotEmpty
                          ? () {
                              final burnController = BurnCardController();
                              Navigator.of(context).pushReplacement(
                                ScaleDownRoute(
                                  child: BurnCard(
                                    text: _textEditingController.text,
                                    controller: burnController,
                                  ),
                                  onBurnPressed: burnController.burn,
                                ),
                              );
                            }
                          : null,
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(100),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 10,
                      ),
                      child: const Text('Release'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
