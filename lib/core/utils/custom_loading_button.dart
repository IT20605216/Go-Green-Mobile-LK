import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CustomLoadingButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Color color;
  final String text;

  const CustomLoadingButton({
    Key? key,
    required this.onPressed,
    required this.color,
    required this.text,
  }) : super(key: key);

  @override
  _CustomLoadingButtonState createState() => _CustomLoadingButtonState();
}

class _CustomLoadingButtonState extends State<CustomLoadingButton> {
  bool _isLoading = false;

  void _handlePress() async {
    setState(() => _isLoading = true);
    widget.onPressed();
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: _isLoading ? null : _handlePress,
      style: ElevatedButton.styleFrom(
        backgroundColor: widget.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      ),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.80,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Wrap(
                alignment: WrapAlignment.center,
                children: [
                  const Icon(FontAwesomeIcons.google, size: 20, color: Colors.white),
                  const SizedBox(width: 15),
                  Text(
                    widget.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}