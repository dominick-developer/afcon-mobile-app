import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../data/provider_wizard_models.dart';
import 'provider_wizard_steps/step1_provider_representative.dart';
import 'provider_wizard_steps/step2_provider_info.dart';
import 'provider_wizard_steps/step3_location_coverage.dart';
import 'provider_wizard_steps/step4_service_details.dart';
import 'provider_wizard_steps/step5_documents_submit.dart';

class ProviderWizardScreen extends StatefulWidget {
  const ProviderWizardScreen({super.key});

  @override
  State<ProviderWizardScreen> createState() => _ProviderWizardScreenState();
}

class _ProviderWizardScreenState extends State<ProviderWizardScreen> {
  ProviderWizardState _state = ProviderWizardState();

  void _goToStep(int step) {
    setState(() => _state = _state.copyWith(currentStep: step));
  }

  void _next() => _goToStep(_state.currentStep + 1);

  void _back() {
    if (_state.currentStep == 1) {
      context.pop();
    } else {
      _goToStep(_state.currentStep - 1);
    }
  }

  void _updateState(ProviderWizardState s) => setState(() => _state = s);

  Widget _body() {
    switch (_state.currentStep) {
      case 1:
        return Step1ProviderRepresentative(
          state: _state,
          onStateChanged: _updateState,
          onNext: _next,
        );
      case 2:
        return Step2ProviderInfo(
          state: _state,
          onStateChanged: _updateState,
          onNext: _next,
          onBack: _back,
        );
      case 3:
        return Step3LocationCoverage(
          state: _state,
          onStateChanged: _updateState,
          onNext: _next,
          onBack: _back,
        );
      case 4:
        return Step4ServiceDetails(
          state: _state,
          onStateChanged: _updateState,
          onNext: _next,
          onBack: _back,
        );
      case 5:
        return Step5DocumentsSubmit(
          state: _state,
          onStateChanged: _updateState,
          onBack: _back,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  String _stepLabel(int step) {
    switch (step) {
      case 1:
        return 'Representative';
      case 2:
        return 'Provider Info';
      case 3:
        return 'Location & Coverage';
      case 4:
        return 'Service Details';
      case 5:
        return 'Documents';
      default:
        return '';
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
        title: const Text('Provider Registration'),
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
                    const AlwaysStoppedAnimation(AppColors.violet),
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
                      color: AppColors.violet,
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
}