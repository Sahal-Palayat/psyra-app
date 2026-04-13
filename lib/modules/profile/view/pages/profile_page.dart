import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:psyra/modules/profile/data/profile_data.dart';
import 'package:psyra/core/navigation/bottom_navigation_bar.dart';
import '../../../../core/common_blocs/auth_bloc/auth_bloc.dart';
import '../../../../core/common_blocs/auth_bloc/auth_state.dart';
import '../../../../core/services/api_client_services.dart';

class ProfilePage extends StatefulWidget{
  const ProfilePage({super.key});

  @override 
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>{
  Future<UserProfile>? _profileFuture;
  String? _lastToken;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isEditing = false;
  bool _isSaving = false;
  UserProfile? _currentProfile;

  Future<UserProfile> _fetchProfile(String token) async {
    final dio = ApiClient.dio;
    final response = await dio.get(
      "/profile-app",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    
    // Assuming the API returns the profile object directly
    final profile = UserProfile(
      name: response.data['name'] ?? '',
      phone: response.data['phone'] ?? '',
      email: response.data['email'] ?? '',
      image: response.data['image'] ?? "assets/images/default-user.jpg",
    );

    // Initialize controllers with fetched data
    _nameController.text = profile.name;
    _phoneController.text = profile.phone;
    _emailController.text = profile.email;
    _currentProfile = profile;
    
    return profile;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _toggleEditSave(String token) async {
    if (_isEditing) {
      setState(() => _isSaving = true);
      try {
        final dio = ApiClient.dio;
        await dio.patch(
          "/profile-app",
          data: {
            "name": _nameController.text,
            "phone": _phoneController.text,
            "email": _emailController.text,
          },
          options: Options(headers: {"Authorization": "Bearer $token"}),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile updated successfully!")),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to update profile: $e")),
          );
        }
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }

    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Widget _buildProfileField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: TextField(
        controller: controller,
        enabled: _isEditing,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black),
          filled: true,
          fillColor: _isEditing ? Colors.white : Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.teal),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade100),
          ),
          suffixIcon: _isEditing ? null : const Icon(Icons.lock_outline, size: 18, color: Colors.grey),
        ),
      ),
    );
  }

  @override  
  Widget build(BuildContext context){
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: Text("Please login to view profile")));
        }

        final token = state.accessToken;
        if (_lastToken != token) {
          _lastToken = token;
          _profileFuture = _fetchProfile(token);
        }

        return Scaffold(
          backgroundColor: Colors.grey.shade100,
          appBar: AppBar(
            title: const Text("My Profile", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)), // Already black
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 4),
          body: FutureBuilder<UserProfile>(
            future: _profileFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting && !_isEditing) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 55,
                          backgroundColor: Colors.teal,
                          child: CircleAvatar(
                            radius: 52,
                            backgroundImage: AssetImage("assets/images/default-user.jpg"),
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildProfileField("Full Name", _nameController),
                        _buildProfileField("Phone Number", _phoneController),
                        _buildProfileField("Email Address", _emailController),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              minimumSize: const Size(double.infinity, 52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _isSaving ? null : () => _toggleEditSave(token),
                            child: _isSaving 
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  _isEditing ? "SAVE CHANGES" : "EDIT PROFILE",
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
