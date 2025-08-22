import 'package:flutter/material.dart';
import 'package:voice_assistant/pallete.dart';

class FeatureBox extends StatelessWidget{
  final Color color;
  final String header;
  final String description;

  const FeatureBox({
    super.key,
    required this.color,
    required this.header,
    required this.description
});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 35, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15)
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20).copyWith(left: 15),
        child: Column(
          children: [
           Align(
             alignment: Alignment.centerLeft,
             child:  Text(
               header,
               style: TextStyle(
                   color: Pallete.blackColor,
                   fontSize: 18,
                   fontWeight: FontWeight.bold,
                   fontFamily: 'Cera Pro'
               ),
             ),
           ),
            SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text(
                description,
                style: TextStyle(
                    color: Pallete.blackColor,
                    fontFamily: 'Cera Pro'
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

}