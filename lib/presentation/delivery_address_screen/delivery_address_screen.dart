import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../models/address_model.dart';
import '../../state/cart_state.dart';
import '../../widgets/tendril_app_bar.dart';
import '../../widgets/tendril_footer.dart';

class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  // TODO: Replace with Riverpod/Bloc for production
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _selectedAddressId;
  bool _showNewAddressForm = false;
  bool _saveAddress = true;

  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');

  // Mock saved addresses
  final List<AddressModel> _savedAddresses = [
    AddressModel(
      id: 'addr1',
      fullName: 'Suman G',
      mobileNumber: '+91 98765 43210',
      email: 'suman.g@email.com',
      addressLine1: 'H.No 12-3-456, Street No. 5',
      addressLine2: 'Kukatpally',
      city: 'Hyderabad',
      state: 'Telangana',
      pincode: '500072',
      country: 'India',
      isDefault: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (_savedAddresses.isNotEmpty) {
      _selectedAddressId = _savedAddresses.first.id;
      _showNewAddressForm = false;
    } else {
      _showNewAddressForm = true;
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _proceedToReview() {
    if (_showNewAddressForm || _selectedAddressId == null) {
      if (!_formKey.currentState!.validate()) return;
    }
    setState(() => _isLoading = true);

    Future.microtask(() {
      if (mounted) {
        setState(() => _isLoading = false);
        // Navigate to order confirmation as a simplified flow
        // TODO: In production, navigate to Order Review screen first
        final orderId =
            'T3D${DateTime.now().year.toString().substring(2)}${DateTime.now().month.toString().padLeft(2, '0')}${DateTime.now().day.toString().padLeft(2, '0')}${(1000 + CartState().totalItemCount * 137).toString()}';
        context.push(AppRoutes.orderConfirmationScreen, extra: orderId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    final cart = CartState();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: const TendrilAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Breadcrumb
            Container(
              color: AppTheme.surfaceLight,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.homeScreen),
                    child: CustomIconWidget(
                      iconName: 'home',
                      color: const Color(0xFF666666),
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: const Text(
                      'Cart',
                      style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: Color(0xFF999999),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Delivery Address',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ),

            // Checkout progress
            Container(
              color: AppTheme.surfaceLight,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 16,
              ),
              child: const _CheckoutProgress(currentStep: 1),
            ),

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
                vertical: 24,
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _AddressFormSection(
                            savedAddresses: _savedAddresses,
                            selectedAddressId: _selectedAddressId,
                            showNewAddressForm: _showNewAddressForm,
                            saveAddress: _saveAddress,
                            formKey: _formKey,
                            fullNameController: _fullNameController,
                            mobileController: _mobileController,
                            emailController: _emailController,
                            address1Controller: _address1Controller,
                            address2Controller: _address2Controller,
                            cityController: _cityController,
                            stateController: _stateController,
                            pincodeController: _pincodeController,
                            countryController: _countryController,
                            onAddressSelected: (id) => setState(() {
                              _selectedAddressId = id;
                              _showNewAddressForm = false;
                            }),
                            onAddNewAddress: () => setState(() {
                              _showNewAddressForm = true;
                              _selectedAddressId = null;
                            }),
                            onSaveAddressChanged: (v) =>
                                setState(() => _saveAddress = v ?? true),
                          ),
                        ),
                        const SizedBox(width: 24),
                        SizedBox(
                          width: 300,
                          child: _OrderMiniSummary(cart: cart),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        _AddressFormSection(
                          savedAddresses: _savedAddresses,
                          selectedAddressId: _selectedAddressId,
                          showNewAddressForm: _showNewAddressForm,
                          saveAddress: _saveAddress,
                          formKey: _formKey,
                          fullNameController: _fullNameController,
                          mobileController: _mobileController,
                          emailController: _emailController,
                          address1Controller: _address1Controller,
                          address2Controller: _address2Controller,
                          cityController: _cityController,
                          stateController: _stateController,
                          pincodeController: _pincodeController,
                          countryController: _countryController,
                          onAddressSelected: (id) => setState(() {
                            _selectedAddressId = id;
                            _showNewAddressForm = false;
                          }),
                          onAddNewAddress: () => setState(() {
                            _showNewAddressForm = true;
                            _selectedAddressId = null;
                          }),
                          onSaveAddressChanged: (v) =>
                              setState(() => _saveAddress = v ?? true),
                        ),
                        const SizedBox(height: 20),
                        _OrderMiniSummary(cart: cart),
                      ],
                    ),
            ),

            // Proceed button
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 40 : 16,
              ).copyWith(bottom: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _proceedToReview,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : CustomIconWidget(
                          iconName: 'arrow_forward',
                          color: Colors.white,
                          size: 18,
                        ),
                  label: Text(
                    _isLoading ? 'Processing...' : 'Proceed to Order Review',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            const TendrilFooter(),
          ],
        ),
      ),
    );
  }
}

class _CheckoutProgress extends StatelessWidget {
  final int currentStep;

  const _CheckoutProgress({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = ['Cart', 'Delivery Address', 'Order Review', 'Payment'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(steps.length * 2 - 1, (i) {
        if (i.isOdd) {
          return Expanded(
            child: Container(
              height: 2,
              color: i ~/ 2 < currentStep
                  ? AppTheme.primary
                  : AppTheme.borderLight,
            ),
          );
        }
        final stepIndex = i ~/ 2;
        final isDone = stepIndex < currentStep;
        final isActive = stepIndex == currentStep;
        return Column(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isDone || isActive
                    ? AppTheme.primary
                    : AppTheme.surfaceVariantLight,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone || isActive
                      ? AppTheme.primary
                      : AppTheme.borderLight,
                  width: 1.5,
                ),
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : Text(
                        '${stepIndex + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isActive
                              ? Colors.white
                              : const Color(0xFF888888),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              steps[stepIndex],
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppTheme.primary : const Color(0xFF888888),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _AddressFormSection extends StatelessWidget {
  final List<AddressModel> savedAddresses;
  final String? selectedAddressId;
  final bool showNewAddressForm;
  final bool saveAddress;
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameController;
  final TextEditingController mobileController;
  final TextEditingController emailController;
  final TextEditingController address1Controller;
  final TextEditingController address2Controller;
  final TextEditingController cityController;
  final TextEditingController stateController;
  final TextEditingController pincodeController;
  final TextEditingController countryController;
  final Function(String) onAddressSelected;
  final VoidCallback onAddNewAddress;
  final Function(bool?) onSaveAddressChanged;

  const _AddressFormSection({
    required this.savedAddresses,
    required this.selectedAddressId,
    required this.showNewAddressForm,
    required this.saveAddress,
    required this.formKey,
    required this.fullNameController,
    required this.mobileController,
    required this.emailController,
    required this.address1Controller,
    required this.address2Controller,
    required this.cityController,
    required this.stateController,
    required this.pincodeController,
    required this.countryController,
    required this.onAddressSelected,
    required this.onAddNewAddress,
    required this.onSaveAddressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Saved addresses
        if (savedAddresses.isNotEmpty) ...[
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderLight),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'location_on',
                      color: AppTheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Saved Addresses',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...savedAddresses.map(
                  (addr) => GestureDetector(
                    onTap: () => onAddressSelected(addr.id),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: selectedAddressId == addr.id
                            ? AppTheme.primaryContainer
                            : AppTheme.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedAddressId == addr.id
                              ? AppTheme.primary
                              : AppTheme.borderLight,
                          width: selectedAddressId == addr.id ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Radio<String>(
                            value: addr.id,
                            groupValue: selectedAddressId,
                            onChanged: (v) {
                              if (v != null) onAddressSelected(v);
                            },
                            activeColor: AppTheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      addr.fullName,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                    if (addr.isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primary,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: const Text(
                                          'Default',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  addr.formattedAddress,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF555555),
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Phone: ${addr.mobileNumber}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF555555),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onAddNewAddress,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppTheme.primary,
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      color: showNewAddressForm
                          ? AppTheme.primaryContainer
                          : Colors.transparent,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'add_location_alt',
                          color: AppTheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Add New Address',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // New address form
        if (showNewAddressForm || savedAddresses.isEmpty)
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderLight),
            ),
            padding: const EdgeInsets.all(20),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'edit_location_alt',
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'New Delivery Address',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Row 1: Name + Mobile
                  isWide
                      ? Row(
                          children: [
                            Expanded(
                              child: _FormField(
                                controller: fullNameController,
                                label: 'Full Name *',
                                hint: 'Enter your full name',
                                validator: _requiredValidator,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _FormField(
                                controller: mobileController,
                                label: 'Mobile Number *',
                                hint: '+91 XXXXX XXXXX',
                                keyboardType: TextInputType.phone,
                                validator: _mobileValidator,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _FormField(
                              controller: fullNameController,
                              label: 'Full Name *',
                              hint: 'Enter your full name',
                              validator: _requiredValidator,
                            ),
                            const SizedBox(height: 16),
                            _FormField(
                              controller: mobileController,
                              label: 'Mobile Number *',
                              hint: '+91 XXXXX XXXXX',
                              keyboardType: TextInputType.phone,
                              validator: _mobileValidator,
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),

                  _FormField(
                    controller: emailController,
                    label: 'Email Address *',
                    hint: 'your@email.com',
                    keyboardType: TextInputType.emailAddress,
                    validator: _emailValidator,
                  ),
                  const SizedBox(height: 16),

                  _FormField(
                    controller: address1Controller,
                    label: 'Address Line 1 *',
                    hint: 'House No., Street Name',
                    validator: _requiredValidator,
                  ),
                  const SizedBox(height: 16),

                  _FormField(
                    controller: address2Controller,
                    label: 'Address Line 2',
                    hint: 'Area, Landmark (Optional)',
                  ),
                  const SizedBox(height: 16),

                  // City + State
                  isWide
                      ? Row(
                          children: [
                            Expanded(
                              child: _FormField(
                                controller: cityController,
                                label: 'City *',
                                hint: 'Enter city',
                                validator: _requiredValidator,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _StateDropdown(
                                controller: stateController,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _FormField(
                              controller: cityController,
                              label: 'City *',
                              hint: 'Enter city',
                              validator: _requiredValidator,
                            ),
                            const SizedBox(height: 16),
                            _StateDropdown(controller: stateController),
                          ],
                        ),
                  const SizedBox(height: 16),

                  // Pincode + Country
                  isWide
                      ? Row(
                          children: [
                            Expanded(
                              child: _FormField(
                                controller: pincodeController,
                                label: 'Pincode *',
                                hint: '500001',
                                keyboardType: TextInputType.number,
                                validator: _pincodeValidator,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _FormField(
                                controller: countryController,
                                label: 'Country',
                                hint: 'India',
                                enabled: false,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _FormField(
                              controller: pincodeController,
                              label: 'Pincode *',
                              hint: '500001',
                              keyboardType: TextInputType.number,
                              validator: _pincodeValidator,
                            ),
                            const SizedBox(height: 16),
                            _FormField(
                              controller: countryController,
                              label: 'Country',
                              hint: 'India',
                              enabled: false,
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),

                  // Save checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: saveAddress,
                        onChanged: onSaveAddressChanged,
                      ),
                      const Text(
                        'Save this address for future orders',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? _mobileValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }
    if (value.replaceAll(RegExp(r'[^0-9]'), '').length < 10) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Pincode is required';
    if (value.trim().length != 6) return 'Enter a valid 6-digit pincode';
    return null;
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool enabled;

  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          enabled: enabled,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)),
            filled: true,
            fillColor: enabled
                ? AppTheme.surfaceLight
                : AppTheme.surfaceVariantLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.error),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _StateDropdown extends StatefulWidget {
  final TextEditingController controller;
  const _StateDropdown({required this.controller});

  @override
  State<_StateDropdown> createState() => _StateDropdownState();
}

class _StateDropdownState extends State<_StateDropdown> {
  final List<String> _states = [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Delhi',
    'Puducherry',
  ];

  String? _selectedState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'State *',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _selectedState,
          hint: const Text(
            'Select State',
            style: TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)),
          ),
          validator: (v) => v == null ? 'Please select a state' : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppTheme.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF1A1A1A),
            fontFamily: 'Plus Jakarta Sans',
          ),
          isExpanded: true,
          items: _states
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) {
            setState(() => _selectedState = v);
            widget.controller.text = v ?? '';
          },
        ),
      ],
    );
  }
}

class _OrderMiniSummary extends StatelessWidget {
  final CartState cart;

  const _OrderMiniSummary({required this.cart});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cart,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderLight),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 16),

              ...cart.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: CustomImageWidget(
                          imageUrl: item.product.imageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.contain,
                          semanticLabel: item.product.semanticLabel,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.product.itemName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1A1A1A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Qty: ${item.quantity}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${item.total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(color: AppTheme.borderLight),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Subtotal',
                    style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
                  ),
                  Text(
                    '₹${cart.subtotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shipping + Packaging',
                    style: TextStyle(fontSize: 13, color: Color(0xFF555555)),
                  ),
                  Text(
                    '₹${(cart.shippingCost + cart.packagingCost).toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
              if (cart.discountAmount > 0) ...[
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Discount',
                      style: TextStyle(fontSize: 13, color: AppTheme.primary),
                    ),
                    Text(
                      '-₹${cart.discountAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),
              const Divider(color: AppTheme.borderLight),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Grand Total',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    '₹${cart.grandTotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
