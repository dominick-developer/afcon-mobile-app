import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/business_wizard_models.dart';
import 'wizard_steps/step1_representative.dart';
import 'wizard_steps/step2_business_info.dart';
import 'wizard_steps/step3_location.dart';
import 'wizard_steps/step4_contact.dart';
import 'wizard_steps/step5_documents.dart';

class BusinessWizardScreen extends StatefulWidget {
  const BusinessWizardScreen({super.key});

  @override
  State<BusinessWizardScreen> createState() => _BusinessWizardScreenState();
}

class _BusinessWizardScreenState extends State<BusinessWizardScreen> {
  BusinessWizardState _state = BusinessWizardState();

  void _goToStep(int step) {
    setState(() {
      _state = _state.copyWith(currentStep: step);
    });
  }

  void _next() => _goToStep(_state.currentStep + 1);
  void _back() {
    if (_state.currentStep == 1) {
      context.pop();
    } else {
      _goToStep(_state.currentStep - 1);
    }
  }

  void _updateState(BusinessWizardState newState) {
    setState(() => _state = newState);
  }
Widget _body() {
  switch (_state.currentStep) {
    case 1:
      return Step1Representative(
        state: _state,
        onStateChanged: _updateState,
        onNext: _next,
      );
    case 2:
      return Step2BusinessInfo(
        state: _state,
        onStateChanged: _updateState,
        onNext: _next,
        onBack: _back,
      );
    case 3:
      return Step3Location(
        state: _state,
        onStateChanged: _updateState,
        onNext: _next,
        onBack: _back,
      );
    case 4:
      return Step4Contact(
        state: _state,
        onStateChanged: _updateState,
        onNext: _next,
        onBack: _back,
      );
    case 5:
      return Step5Documents(
        state: _state,
        onStateChanged: _updateState,
        onBack: _back,
      );
    default:
      return const SizedBox.shrink();
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pale,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _back,
        ),
        title: const Text('Business Registration'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: _state.currentStep / 5,
                minHeight: 6,
                backgroundColor: AppColors.border,
                valueColor:
                    const AlwaysStoppedAnimation(AppColors.green),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Text(
                    'Step ${_state.currentStep} of 5',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _stepLabel(_state.currentStep),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: AppColors.green,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                child: _body(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _stepLabel(int step) {
    switch (step) {
      case 1:
        return 'Representative';
      case 2:
        return 'Business Info';
      case 3:
        return 'Location';
      case 4:
        return 'Contact & Hours';
      case 5:
        return 'Documents';
      default:
        return '';
    }
  }
}