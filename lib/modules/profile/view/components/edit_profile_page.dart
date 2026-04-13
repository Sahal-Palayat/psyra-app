import 'package:flutter/material.dart';
import 'package:psyra/modules/profile/data/profile_data.dart';

class EditProfilePage extends StatefulWidget{
  final UserProfile user;
  const EditProfilePage ({super.key,required this.user});

  @override 
  State <EditProfilePage> createState() => _EditProfilePageState();

}
class _EditProfilePageState extends State<EditProfilePage>{
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController imageController;
  final _formKey = GlobalKey<FormState>();

  @override 
  void initState(){
    super.initState();
    nameController  = TextEditingController(text:widget.user.name);
    phoneController  = TextEditingController(text:widget.user.phone);
    emailController  = TextEditingController(text:widget.user.email);
    imageController = TextEditingController(text:widget.user.image);
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    imageController.dispose();
    super.dispose();
  }

  void saveProfile(){
    if (!_formKey.currentState!.validate()) return;

    final updatedUser = UserProfile(
      name: nameController.text,
      phone: phoneController.text,
      email: emailController.text,
      image: imageController.text
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully")),
    );
    Navigator.pop(context,updatedUser);
  }
  // Widget buildField
  Widget buildField (String label , TextEditingController controller, {TextInputType? keyboardType, String? Function(String?)? validator}){
    return Padding(
      padding:const EdgeInsets.symmetric(vertical: 10),
      child:TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator ?? (v) => (v == null || v.isEmpty) ? "Required" : null,
        decoration: InputDecoration(
          labelText: label,
          border : const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          filled: true,
        ),
      )
    );
  }

  @override 
  Widget build (BuildContext context){
    return Scaffold(
      appBar:AppBar(
        title:const Text("Edit Profile"),
        centerTitle: true,
      ),
      body:Padding(
        padding:const EdgeInsets.all(16),
        child:Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    buildField("Profile Image URL", imageController, keyboardType: TextInputType.url),
                    buildField("Name", nameController),
                    buildField("Phone", phoneController, keyboardType: TextInputType.phone),
                    buildField("Email", emailController, keyboardType: TextInputType.emailAddress),
                  ],
                ),
              ),
            ),
            const SizedBox(height:20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: saveProfile, 
                child: const Text("Save Profile")
              ),
            ),
          ],
        )
      )
    );

  }
}
