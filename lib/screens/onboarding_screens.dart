import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../state/state_provider.dart';
import '../theme/app_theme.dart';

class OnboardingWizardScreen extends StatefulWidget {
  const OnboardingWizardScreen({super.key});

  @override
  State<OnboardingWizardScreen> createState() => _OnboardingWizardScreenState();
}

class _OnboardingWizardScreenState extends State<OnboardingWizardScreen> {
  // Registration Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // Login Controllers
  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController = TextEditingController();

  // OTP Controller
  final TextEditingController _otpController = TextEditingController();

  final _formKeyReg = GlobalKey<FormState>();
  final _formKeyLog = GlobalKey<FormState>();

  String? _selectedPlan;
  String _selectedPaymentMethod = 'PhonePe';
  bool _showSuccessAnimation = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    // Determine current onboarding view based on AppState
    Widget activeView;
    String stepTitle = "";
    double progress = 0.0;

    if (!appState.isRegistered) {
      activeView = _buildRegistrationView(appState);
      stepTitle = "1. Sign Up";
      progress = 0.15;
    } else if (!appState.isPhoneVerified) {
      activeView = _buildOtpView(appState);
      stepTitle = "2. OTP Verify";
      progress = 0.3;
    } else if (!appState.isLoggedIn) {
      activeView = _buildLoginView(appState);
      stepTitle = "3. Log In";
      progress = 0.45;
    } else if (!appState.isMedicalIdUploaded) {
      activeView = _buildMedicalIdUploadView(appState);
      stepTitle = "4. Medical ID";
      progress = 0.6;
    } else if (appState.medicalIdVerificationStatus == 'pending') {
      activeView = _buildMedicalIdPendingView(appState);
      stepTitle = "5. Admin Review";
      progress = 0.75;
    } else if (appState.medicalIdVerificationStatus == 'rejected') {
      activeView = _buildMedicalIdRejectedView(appState);
      stepTitle = "Verification Failed";
      progress = 0.6;
    } else if (!appState.isSubscriptionPaid) {
      if (_selectedPlan == null) {
        activeView = _buildSubscriptionPlansView(appState);
        stepTitle = "6. Choose Plan";
        progress = 0.85;
      } else {
        activeView = _buildPaymentView(appState);
        stepTitle = "7. Payment";
        progress = 0.95;
      }
    } else {
      activeView = _buildPlanActivatedView(appState);
      stepTitle = "Ready!";
      progress = 1.0;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_rounded, color: AppTheme.copperOrange, size: 18),
            const SizedBox(width: 8),
            Text(
              stepTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          // Developer Reset Button
          TextButton.icon(
            onPressed: () {
              appState.resetOnboarding();
              setState(() {
                _selectedPlan = null;
                _otpController.clear();
              });
            },
            icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.grey),
            label: const Text('Reset', style: TextStyle(color: Colors.grey, fontSize: 11)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Onboarding Step Progress Indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.copperOrange),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: activeView,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. REGISTRATION VIEW
  Widget _buildRegistrationView(AppState appState) {
    return Form(
      key: _formKeyReg,
      child: Column(
        key: const ValueKey('reg_form'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFFE0F2FE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Color(0xFF0284C7),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Join Sinus Core',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Create your medical preparation account',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildTextField('Full Name', _fullNameController, Icons.person_outline_rounded, 'Enter full name'),
          const SizedBox(height: 16),
          _buildTextField('Email Address', _emailController, Icons.email_outlined, 'name@hospital.com', isEmail: true),
          const SizedBox(height: 16),
          _buildTextField('Phone Number', _phoneController, Icons.phone_android_outlined, 'Enter phone number', isPhone: true),
          const SizedBox(height: 16),
          _buildTextField('Password', _passwordController, Icons.lock_outline_rounded, 'Choose a secure password', isPassword: true),
          const SizedBox(height: 16),
          _buildTextField('Confirm Password', _confirmPasswordController, Icons.lock_outline_rounded, 'Verify password', isConfirmPassword: true),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                if (_formKeyReg.currentState?.validate() ?? false) {
                  appState.registerUser(
                    _fullNameController.text,
                    _emailController.text,
                    _phoneController.text,
                    _passwordController.text,
                  );
                }
              },
              child: const Text('REGISTER'),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () {
                // Instantly mark as registered to show login
                appState.registerUser("Dr. Student", "student@sinus.com", "9876543210", "password");
              },
              child: const Text('Already registered? Log In', style: TextStyle(color: AppTheme.copperOrange, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // 2. OTP VERIFICATION VIEW
  Widget _buildOtpView(AppState appState) {
    return Column(
      key: const ValueKey('otp_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phonelink_ring_rounded,
                  color: AppTheme.correctGreen,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Verify Phone Number',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 8),
              Text(
                'We sent a verification code to ${_phoneController.text.isNotEmpty ? _phoneController.text : "your registered number"}.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.lightCopper,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Simulated OTP: 1234',
                  style: TextStyle(color: AppTheme.copperOrange, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Verification Code',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 8),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            counterText: "",
            hintText: '••••',
            hintStyle: const TextStyle(color: Colors.grey, letterSpacing: 8),
            prefixIcon: const Icon(Icons.security_rounded, color: AppTheme.copperOrange),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (_otpController.text == '1234') {
                // Show message: Account Created
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) {
                    return AlertDialog(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: const Text('Account Created!', textAlign: TextAlign.center),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.check_circle_rounded, color: AppTheme.correctGreen, size: 54),
                          SizedBox(height: 16),
                          Text('Your registration is complete. Let\'s log in to verify your credentials.', textAlign: TextAlign.center),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            appState.verifyPhone();
                          },
                          child: const Text('CONTINUE TO LOGIN ➔', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.copperOrange)),
                        ),
                      ],
                    );
                  },
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Invalid code! Please use 1234 to verify.')),
                );
              }
            },
            child: const Text('VERIFY PHONE NUMBER'),
          ),
        ),
      ],
    );
  }

  // 3. LOGIN VIEW
  Widget _buildLoginView(AppState appState) {
    return Form(
      key: _formKeyLog,
      child: Column(
        key: const ValueKey('login_form'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.waving_hand_rounded,
                    color: AppTheme.copperOrange,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enter credentials to access preparation',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildTextField('Email Address', _loginEmailController, Icons.email_outlined, 'name@hospital.com', isEmail: true),
          const SizedBox(height: 16),
          _buildTextField('Password', _loginPasswordController, Icons.lock_outline_rounded, 'Enter password', isPassword: true),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                appState.loginUser();
              },
              child: const Text('LOG IN'),
            ),
          ),
        ],
      ),
    );
  }

  // 4. MEDICAL ID UPLOAD VIEW
  Widget _buildMedicalIdUploadView(AppState appState) {
    return Column(
      key: const ValueKey('medical_id_upload'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.lightCopper,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.badge_rounded,
                  color: AppTheme.copperOrange,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Submit Medical ID',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 6),
              const Text(
                'Verify your medical credentials to unlock full-syllabus simulators and year-wise mock tests.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        // Visual Upload Box
        GestureDetector(
          onTap: () {
            appState.uploadMedicalId();
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5, style: BorderStyle.solid),
            ),
            child: Column(
              children: [
                const Icon(Icons.cloud_upload_rounded, color: AppTheme.copperOrange, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'Tap to upload Medical Registration/ID',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'PDF, JPEG or PNG (Max 5MB)',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Helper tips
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F9FF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFBAE6FD)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.info_rounded, color: Color(0xFF0284C7), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Notice: Verification is processed immediately by our simulated admin engine for demonstration.',
                  style: TextStyle(fontSize: 11.5, color: Color(0xFF0369A1), height: 1.35),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              appState.uploadMedicalId();
            },
            child: const Text('SUBMIT FOR VERIFICATION'),
          ),
        ),
      ],
    );
  }

  // 5. MEDICAL ID PENDING VIEW (WITH TOGGLES)
  Widget _buildMedicalIdPendingView(AppState appState) {
    return Column(
      key: const ValueKey('medical_id_pending'),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFFEF3C7),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.pending_actions_rounded,
            color: Colors.amber,
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Admin Verifying Medical ID',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        const Text(
          'Please wait while our verification team reviews your documents. For presentation testing, choose an admin action below:',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.4),
        ),
        const SizedBox(height: 32),
        // Simulation Panel Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'SIMULATE ADMIN ACTIONS',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.8),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.correctGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  appState.setMedicalIdStatus('approved');
                },
                icon: const Icon(Icons.verified_rounded, color: Colors.white),
                label: const Text('APPROVE MEDICAL ID'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.incorrectRed,
                  side: const BorderSide(color: AppTheme.incorrectRed),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  appState.setMedicalIdStatus('rejected');
                },
                icon: const Icon(Icons.gpp_bad_rounded, color: AppTheme.incorrectRed),
                label: const Text('REJECT AS INVALID ID'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 5B. MEDICAL ID REJECTED VIEW
  Widget _buildMedicalIdRejectedView(AppState appState) {
    return Column(
      key: const ValueKey('medical_id_rejected'),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFFEE2E2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.gpp_bad_rounded,
            color: AppTheme.incorrectRed,
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Verification Rejected',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        const Text(
          'The admin rejected the uploaded document because the registration number did not match government registries. Please upload a clear photo of your medical certificate.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.4),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              appState.resetOnboarding();
              // Retain login & phone verified, just reset the upload
              appState.registerUser("Dr. Student", "student@sinus.com", "9876543210", "password");
              appState.verifyPhone();
              appState.loginUser();
            },
            child: const Text('RE-SUBMIT MEDICAL ID'),
          ),
        ),
      ],
    );
  }

  // 6. SUBSCRIPTION PLANS VIEW
  Widget _buildSubscriptionPlansView(AppState appState) {
    return Column(
      key: const ValueKey('subscription_plans'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.lightCopper,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.card_membership_rounded,
                  color: AppTheme.copperOrange,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unlock Sinus Core Prep',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              const Text(
                'Select a subscription plan that fits your study needs',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Plan 1: Basic Plan
        _buildPlanCard(
          title: 'Basic Plan',
          badge: 'Custom Tests Only',
          price: '₹499/mo',
          features: ['Custom MCQ test generator', 'Basic statistics review', 'Bookmarking tools'],
          color: const Color(0xFF3B82F6),
          onTap: () {
            setState(() {
              _selectedPlan = 'Basic Plan';
            });
          },
        ),
        const SizedBox(height: 16),
        // Plan 2: Year-wise Premium Plan
        _buildPlanCard(
          title: 'Year-wise Premium Plan',
          badge: 'Most Popular',
          price: '₹1,299/mo',
          features: ['Full grand mock exams (GTs)', 'Year-wise exam bundles', 'Step-by-step result tracking', 'High-yield points list'],
          color: AppTheme.copperOrange,
          onTap: () {
            setState(() {
              _selectedPlan = 'Year-wise Premium Plan';
            });
          },
        ),
        const SizedBox(height: 16),
        // Plan 3: General Test Plan
        _buildPlanCard(
          title: 'General Test Plan',
          badge: 'Pre plan',
          price: '₹899/mo',
          features: ['All syllabus general tests', 'National rank prediction', 'Subject weakness analytics'],
          color: const Color(0xFF10B981),
          onTap: () {
            setState(() {
              _selectedPlan = 'General Test Plan';
            });
          },
        ),
      ],
    );
  }

  // 7. PAYMENT SIMULATION VIEW
  Widget _buildPaymentView(AppState appState) {
    return Column(
      key: const ValueKey('payment_view'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFFFAF5FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.purple,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Complete Your Checkout',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              Text(
                'Subscribing to: $_selectedPlan',
                style: const TextStyle(fontSize: 13, color: AppTheme.copperOrange, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          'SELECT PAYMENT METHOD',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.8),
        ),
        const SizedBox(height: 12),
        // PhonePe option
        _buildPaymentMethodTile('PhonePe', Icons.account_balance_wallet_rounded, const Color(0xFF5B21B6)),
        const SizedBox(height: 10),
        // Cashfree option
        _buildPaymentMethodTile('Cashfree Payment Gateway', Icons.payment_rounded, const Color(0xFF0284C7)),
        const SizedBox(height: 10),
        // UPI option
        _buildPaymentMethodTile('UPI / Google Pay', Icons.qr_code_rounded, const Color(0xFF0F766E)),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _selectedPlan = null;
                  });
                },
                child: const Text('BACK'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    _showSuccessAnimation = true;
                  });
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (mounted) {
                      appState.choosePlanAndPay(_selectedPlan!);
                    }
                  });
                },
                child: const Text('PAY SECURELY'),
              ),
            ),
          ],
        ),
        if (_showSuccessAnimation) ...[
          const SizedBox(height: 24),
          const Center(
            child: CircularProgressIndicator(color: AppTheme.copperOrange),
          ),
        ],
      ],
    );
  }

  // 8. PLAN ACTIVATED VIEW
  Widget _buildPlanActivatedView(AppState appState) {
    return Column(
      key: const ValueKey('plan_activated'),
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFFECFDF5),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_rounded,
            color: AppTheme.correctGreen,
            size: 54,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Workspace Activated!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        const SizedBox(height: 8),
        Text(
          'Congratulations, your ${appState.activePlan} is fully activated. You now have full access to mock tests, heatmap stats, and study goals.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: Colors.grey, height: 1.45),
        ),
        const SizedBox(height: 32),
        // Badge showing status
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.lightCopper,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.verified_user_rounded, color: AppTheme.copperOrange),
              SizedBox(width: 8),
              Text(
                'Status: Premium Academic Access Active',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.copperOrange),
              ),
            ],
          ),
        ),
        const SizedBox(height: 48),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              // Navigating directly opens the dashboard, main.dart checks login & paid status
              // No pop needed, notifyListeners does it
            },
            child: const Text('LET\'S START PREPARATION!'),
          ),
        ),
      ],
    );
  }

  // Custom helper widgets
  Widget _buildTextField(String label, TextEditingController controller, IconData icon, String hint,
      {bool isPassword = false, bool isEmail = false, bool isPhone = false, bool isConfirmPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: isEmail
              ? TextInputType.emailAddress
              : isPhone
                  ? TextInputType.phone
                  : TextInputType.text,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label is required';
            }
            if (isEmail && !value.contains('@')) {
              return 'Invalid email address';
            }
            if (isPhone && value.length < 10) {
              return 'Invalid phone number';
            }
            if (isConfirmPassword && value != _passwordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
            prefixIcon: Icon(icon, color: AppTheme.copperOrange, size: 20),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.copperOrange, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String badge,
    required String price,
    required List<String> features,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                price,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFF1F5F9)),
              const SizedBox(height: 8),
              ...features.map((feat) => Padding(
                    padding: const EdgeInsets.only(bottom: 6.0),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: color, size: 14),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feat,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(String name, IconData icon, Color color) {
    final isSelected = _selectedPaymentMethod == name;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.copperOrange : const Color(0xFFE2E8F0),
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? AppTheme.copperOrange : color),
        title: Text(
          name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: const Color(0xFF1E293B),
          ),
        ),
        trailing: Radio<String>(
          value: name,
          groupValue: _selectedPaymentMethod,
          activeColor: AppTheme.copperOrange,
          onChanged: (value) {
            setState(() {
              if (value != null) _selectedPaymentMethod = value;
            });
          },
        ),
        onTap: () {
          setState(() {
            _selectedPaymentMethod = name;
          });
        },
      ),
    );
  }
}
