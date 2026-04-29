import 'package:flutter/material.dart'; 

// ignore: must_be_immutable
class MyTextBox extends StatelessWidget {
  final String text;
  final String sectionName;
  void Function()?onPressed;
  
  MyTextBox({
    super.key,
    required this.text,
    required this.sectionName,
    required this.onPressed,
    });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.only(
        left: 15,
        bottom:15,
      ),
      margin: const EdgeInsets.only(left:20,right:20,top:20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //SECTION Name
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              //section name
              Text(sectionName),

              //editing button
              IconButton(
                onPressed: onPressed, 
                icon: const Icon(Icons.settings),
                color: Colors.grey[400],
              ),
            ],
          ),

          //text
          Text(text),
        ],
      ),
    );
  }
}