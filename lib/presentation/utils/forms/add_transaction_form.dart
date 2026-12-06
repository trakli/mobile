import 'package:collection/collection.dart';
import 'package:currency_picker/currency_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:trakli/core/constants/config_constants.dart';
import 'package:trakli/domain/entities/category_entity.dart';
import 'package:trakli/domain/entities/group_entity.dart';
import 'package:trakli/domain/entities/media_file_entity.dart';
import 'package:trakli/domain/entities/party_entity.dart';
import 'package:trakli/presentation/transactions/transaction_extras_section.dart';
import 'package:trakli/domain/entities/transaction_complete_entity.dart';
import 'package:trakli/domain/entities/wallet_entity.dart';
import 'package:trakli/gen/assets.gen.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/category/add_category_screen.dart';
import 'package:trakli/presentation/category/cubit/category_cubit.dart';
import 'package:trakli/presentation/config/cubit/config_cubit.dart';
import 'package:trakli/presentation/groups/cubit/group_cubit.dart';
import 'package:trakli/presentation/parties/cubit/party_cubit.dart';
import 'package:trakli/presentation/transactions/cubit/transaction_cubit.dart';
import 'package:trakli/presentation/utils/app_navigator.dart';
import 'package:trakli/presentation/utils/bottom_sheets/select_wallet_bottom_sheet.dart';
import 'package:trakli/presentation/utils/custom_dropdown_search.dart';
import 'package:trakli/presentation/utils/design_tokens.dart';
import 'package:trakli/presentation/utils/dialogs/add_party_dialog.dart';
import 'package:trakli/presentation/utils/enums.dart';
import 'package:trakli/presentation/utils/helpers.dart';
import 'package:trakli/presentation/wallets/add_wallet_screen.dart';
import 'package:trakli/presentation/wallets/cubit/wallet_cubit.dart';
import 'package:trakli/presentation/widgets/attachment/attachment_display_cache.dart';
import 'package:trakli/presentation/transactions/transaction_intent_selector.dart';
import 'package:trakli/presentation/widgets/attachment/attachment_list_item.dart';
import 'package:trakli/presentation/widgets/attachment/attachment_list_view.dart';
import 'package:trakli/presentation/widgets/attachment/attachment_source_row.dart';
import 'package:trakli/providers/chart_data_provider.dart';

class AddTransactionForm extends StatefulWidget {
  final TransactionType transactionType;
  final Color accentColor;
  final TransactionCompleteEntity? transactionCompleteEntity;

  const AddTransactionForm({
    super.key,
    this.transactionType = TransactionType.income,
    this.accentColor = const Color(0xFFEB5757),
    this.transactionCompleteEntity,
  });

  @override
  State<AddTransactionForm> createState() => _AddTransactionFormState();
}

class _AddTransactionFormState extends State<AddTransactionForm>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int? selectedIndex;
  DateFormat dateFormat = DateFormat('dd-MM-yyy');
  DateFormat timeFormat = DateFormat('h:mm:a');
  DateTime date = DateTime.now();
  TimeOfDay time = TimeOfDay.now();
  TextEditingController dateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  TextEditingController walletController = TextEditingController();

  // TextEditingController partyController = TextEditingController();
  Currency? currency;
  TransactionIntent _selectedIntent = TransactionIntent.regular;
  final _extras = TransactionExtrasController();
  WalletEntity? selectedWallet;
  CategoryEntity? selectedCategory;
  PartyEntity? selectedParty;
  GroupEntity? selectedGroup;
  List<String> attachedFilePaths = [];
  List<MediaFileEntity> existingMedia = [];
  final pieData = StatisticsProvider().getPieData;
  final _formKey = GlobalKey<FormState>();

  List<AttachmentListItem> get _allAttachments => [
        ...existingMedia.map((m) => ExistingAttachment(m)),
        ...attachedFilePaths.map((p) => NewLocalAttachment(p)),
      ];

  void _addAttachmentPath(String? path) {
    if (path == null || !mounted) return;
    try {
      setState(() => attachedFilePaths = [...attachedFilePaths, path]);
    } catch (_) {
      if (mounted) {
        showSnackBar(message: LocaleKeys.unknownErrorDesc.tr());
      }
    }
  }

  void _handleRemove(AttachmentListItem item) {
    switch (item) {
      case ExistingAttachment(media: final m):
        context.read<TransactionCubit>().deleteMedia(m.path);
        setState(
            () => existingMedia = existingMedia.where((e) => e != m).toList());
        break;
      case NewLocalAttachment(path: final p):
        setState(() => attachedFilePaths =
            attachedFilePaths.where((path) => path != p).toList());
        break;
    }
  }

  @override
  void dispose() {
    AttachmentDisplayCache.clear();
    _extras.dispose();
    super.dispose();
  }

  setAmountController(Currency? currency) {
    if (widget.transactionCompleteEntity != null) {
      amountController.text =
          widget.transactionCompleteEntity!.transaction.amount.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.transactionCompleteEntity != null) {
      final existingIntent =
          widget.transactionCompleteEntity!.transaction.intent;
      _selectedIntent = existingIntent.availableFor(widget.transactionType)
          ? existingIntent
          : TransactionIntent.regular;
      _extras.populateFrom(
        widget.transactionCompleteEntity!.transaction,
        widget.transactionType,
      );
      if (widget.transactionCompleteEntity!.categories.isNotEmpty) {
        selectedCategory = widget.transactionCompleteEntity!.categories.first;
      }
      setAmountController(currency);
      descriptionController.text =
          widget.transactionCompleteEntity!.transaction.description;
      date = widget.transactionCompleteEntity!.transaction.datetime.toLocal();
      dateController.text = dateFormat.format(
          widget.transactionCompleteEntity!.transaction.datetime.toLocal());
      timeController.text = timeFormat.format(
          widget.transactionCompleteEntity!.transaction.datetime.toLocal());

      if (widget.transactionCompleteEntity?.wallet != null) {
        selectedWallet = widget.transactionCompleteEntity!.wallet;
        walletController.text = selectedWallet!.name;
        // Set currency from wallet
        currency = selectedWallet!.currency;
      }

      if (widget.transactionCompleteEntity?.party != null) {
        selectedParty = widget.transactionCompleteEntity!.party;
      }

      selectedGroup = widget.transactionCompleteEntity!.group;

      if (widget.transactionCompleteEntity!.categories.isNotEmpty) {
        selectedCategory = widget.transactionCompleteEntity!.categories.first;
      }
    } else {
      date = DateTime.now();
      dateController.text = dateFormat.format(date);
      timeController.text = timeFormat.format(date);
      selectedGroup = context.read<TransactionCubit>().state.selectedGroup;

      // Always use default wallet from config
      final configState = context.read<ConfigCubit>().state;
      final defaultWalletConfig =
          configState.getConfigByKey(ConfigConstants.defaultWallet);
      final defaultWalletId = defaultWalletConfig?.value as String?;

      if (defaultWalletId != null) {
        final walletState = context.read<WalletCubit>().state;
        final defaultWallet = walletState.wallets.firstWhereOrNull(
          (wallet) => wallet.clientId == defaultWalletId,
        );

        if (defaultWallet != null) {
          selectedWallet = defaultWallet;
          walletController.text = defaultWallet.name;
          currency = defaultWallet.currency;
        }
      }
    }
    if (widget.transactionCompleteEntity != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final list = widget.transactionCompleteEntity!.files;
        setState(() => existingMedia = list);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tones = context.tones;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 16.h,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.transactionAmount.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            IntrinsicHeight(
              child: Row(
                spacing: 16.w,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: LocaleKeys.exampleAmount.tr(),
                        fillColor: tones.bgSurface,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md.r),
                          borderSide: BorderSide(
                            color: widget.accentColor,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return LocaleKeys.amountIsRequired.tr();
                        }
                        final number = double.tryParse(value);
                        if (number == null) {
                          return LocaleKeys.mustBeNumber.tr();
                        }
                        if (number == 0) {
                          return LocaleKeys.amountMustNotBeZero.tr();
                        }
                        return null;
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showCurrencyPicker(
                        context: context,
                        theme: CurrencyPickerThemeData(
                            bottomSheetHeight: 0.7.sh,
                            backgroundColor: tones.bgSurface,
                            flagSize: 24.sp,
                            titleTextStyle: TextStyle(
                              color: tones.textPrimary,
                              fontSize: 16.sp,
                            ),
                            subtitleTextStyle: TextStyle(
                              fontSize: 12.sp,
                              color: tones.textSecondary,
                            )),
                        onSelect: (Currency currencyValue) {
                          setState(() {
                            currency = currencyValue;
                            setAmountController(currency);
                          });
                        },
                      );
                    },
                    child: Container(
                      width: 60.w,
                      constraints: BoxConstraints(
                        maxHeight: 50.h,
                      ),
                      decoration: BoxDecoration(
                        color: tones.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.md.r),
                        border: Border.all(color: tones.borderLight),
                      ),
                      child: Center(
                        child: Text(
                          currency?.code ?? "XAF",
                          style: TextStyle(color: tones.textPrimary),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 16.h),
            TransactionIntentSelector(
              type: widget.transactionType,
              selected: _selectedIntent,
              accentColor: widget.accentColor,
              onChanged: (intent) => setState(() => _selectedIntent = intent),
            ),
            SizedBox(height: 16.h),
            TransactionExtrasSection(
              controller: _extras,
              transactionType: widget.transactionType,
              accentColor: widget.accentColor,
            ),
            Text(
              LocaleKeys.wallet.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            IntrinsicHeight(
              child: Row(
                spacing: 16.w,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      controller: walletController,
                      onTap: () {
                        showCustomBottomSheet(
                          context,
                          color: tones.bgPage,
                          widget: BlocBuilder<WalletCubit, WalletState>(
                            builder: (context, state) {
                              return SelectWalletBottomSheet(
                                wallets: state.wallets,
                                onSelect: (wallet) {
                                  setState(() {
                                    selectedWallet = wallet;
                                    walletController.text = wallet.name;
                                    // Update currency when wallet changes
                                    currency = wallet.currency;
                                  });
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                        );
                      },
                      decoration: InputDecoration(
                        hintText: LocaleKeys.selectWallet.tr(),
                        fillColor: tones.bgSurface,
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadii.md.r),
                          borderSide: BorderSide(
                            color: widget.accentColor,
                          ),
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsets.all(12),
                          child: SvgPicture.asset(
                            Assets.images.arrowDown,
                            colorFilter: ColorFilter.mode(
                              tones.textMuted,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return LocaleKeys.walletIsRequired.tr();
                        }
                        return null;
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AppNavigator.push(context, const AddWalletScreen());
                    },
                    child: Container(
                      width: 60.w,
                      constraints: BoxConstraints(
                        maxHeight: 50.h,
                      ),
                      decoration: BoxDecoration(
                        color: tones.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.md.r),
                        border: Border.all(color: tones.borderLight),
                      ),
                      child: Center(
                        child: Icon(Icons.add, color: tones.textPrimary),
                      ),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              spacing: 16.w,
              children: [
                Expanded(
                  child: Column(
                    spacing: 8.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LocaleKeys.transactionDate.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: tones.textPrimary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      TextFormField(
                        readOnly: true,
                        controller: dateController,
                        decoration: InputDecoration(
                          fillColor: tones.bgSurface,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(12),
                            child: SvgPicture.asset(
                              Assets.images.calendar,
                              colorFilter: ColorFilter.mode(
                                tones.textMuted,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md.r),
                            borderSide: BorderSide(
                              color: widget.accentColor,
                            ),
                          ),
                        ),
                        onTap: () async {
                          final selectDate = await showDatePicker(
                            context: context,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 1000),
                            ),
                            lastDate: DateTime.now().add(
                              const Duration(days: 1000),
                            ),
                          );
                          if (selectDate != null) {
                            setState(() {
                              date = selectDate;
                              dateController.text = dateFormat.format(date);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    spacing: 8.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LocaleKeys.transactionTime.tr(),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: tones.textPrimary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      TextFormField(
                        readOnly: true,
                        controller: timeController,
                        decoration: InputDecoration(
                          fillColor: tones.bgSurface,
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(12),
                            child: SvgPicture.asset(
                              Assets.images.clock,
                              colorFilter: ColorFilter.mode(
                                tones.textMuted,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md.r),
                            borderSide: BorderSide(
                              color: widget.accentColor,
                            ),
                          ),
                        ),
                        onTap: () async {
                          final selectTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (selectTime != null) {
                            setState(() {
                              time = selectTime;
                              date = DateTime(
                                date.year,
                                date.month,
                                date.day,
                                selectTime.hour,
                                selectTime.minute,
                              );
                              timeController.text = timeFormat.format(date);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Text(
              widget.transactionType == TransactionType.expense
                  ? '${LocaleKeys.transactionSentTo.tr()} (${LocaleKeys.party.tr()})'
                  : '${LocaleKeys.transactionReceivedFrom.tr()} (${LocaleKeys.party.tr()})',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            IntrinsicHeight(
              child: Row(
                spacing: 16.w,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BlocBuilder<PartyCubit, PartyState>(
                      builder: (context, state) {
                        return CustomDropdownSearch<PartyEntity>(
                          label: "",
                          accentColor: widget.accentColor,
                          selectedItem: selectedParty,
                          items: (filter, infiniteScrollProps) {
                            return state.parties;
                          },
                          itemAsString: (item) => item.name,
                          onChanged: (value) {
                            setState(() {
                              selectedParty = value;
                            });
                          },
                          compareFn: (i1, i2) => i1.clientId == i2.clientId,
                          filterFn: (el, filter) => el.name
                              .toLowerCase()
                              .contains(filter.toLowerCase()),
                        );
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await showDialog(
                        context: context,
                        builder: (context) {
                          return const AddPartyDialog();
                        },
                      );
                    },
                    child: Container(
                      width: 60.w,
                      constraints: BoxConstraints(
                        maxHeight: 50.h,
                      ),
                      decoration: BoxDecoration(
                        color: tones.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.md.r),
                        border: Border.all(color: tones.borderLight),
                      ),
                      child: Center(
                        child: Icon(Icons.add, color: tones.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<GroupCubit, GroupState>(
              buildWhen: (a, b) => a.groups != b.groups,
              builder: (context, state) {
                if (state.groups.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 16.h),
                    Text(
                      LocaleKeys.group.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: tones.textPrimary,
                          ),
                    ),
                    SizedBox(height: 8.h),
                    CustomDropdownSearch<GroupEntity>(
                      key: const ValueKey('transaction-group-picker'),
                      label: "",
                      accentColor: widget.accentColor,
                      selectedItem: selectedGroup,
                      items: (filter, infiniteScrollProps) => state.groups,
                      itemAsString: (item) => item.name,
                      onChanged: (value) {
                        setState(() {
                          selectedGroup = value;
                        });
                      },
                      compareFn: (i1, i2) => i1.clientId == i2.clientId,
                      filterFn: (el, filter) =>
                          el.name.toLowerCase().contains(filter.toLowerCase()),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 16.h),
            Text(
              LocaleKeys.transactionCategory.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            IntrinsicHeight(
              child: Row(
                spacing: 16.w,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: BlocBuilder<CategoryCubit, CategoryState>(
                      builder: (context, state) {
                        //Category by transaction type
                        final typeCategories = state.categories
                            .where((element) =>
                                element.type == widget.transactionType)
                            .toList();

                        return CustomDropdownSearch<CategoryEntity>(
                          label: "",
                          accentColor: widget.accentColor,
                          selectedItem: selectedCategory,
                          items: (filter, infiniteScrollProps) {
                            return typeCategories;
                          },
                          itemAsString: (item) => item.name,
                          onChanged: (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                          compareFn: (i1, i2) => i1.clientId == i2.clientId,
                          filterFn: (el, filter) => el.name
                              .toLowerCase()
                              .contains(filter.toLowerCase()),
                          validator: (value) => value == null
                              ? LocaleKeys.categoryIsRequired.tr()
                              : null,
                        );
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      AppNavigator.push(
                        context,
                        AddCategoryScreen(
                          accentColor: widget.accentColor,
                          type: widget.transactionType,
                        ),
                      );
                    },
                    child: Container(
                      width: 60.w,
                      constraints: BoxConstraints(
                        maxHeight: 50.h,
                      ),
                      decoration: BoxDecoration(
                        color: tones.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadii.md.r),
                        border: Border.all(color: tones.borderLight),
                      ),
                      child: Center(
                        child: Icon(Icons.add, color: tones.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              LocaleKeys.transactionDescription.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            TextFormField(
              controller: descriptionController,
              decoration: InputDecoration(
                hintText: LocaleKeys.transactionTypeHere.tr(),
                fillColor: tones.bgSurface,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md.r),
                  borderSide: BorderSide(
                    color: widget.accentColor,
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              LocaleKeys.transactionAttachment.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: tones.textPrimary,
                  ),
            ),
            SizedBox(height: 8.h),
            AttachmentSourceRow(
              accentColor: widget.accentColor,
              onFileAdded: _addAttachmentPath,
            ),
            if (_allAttachments.isNotEmpty) ...[
              SizedBox(height: 12.h),
              SizedBox(
                height: 72.h,
                child: AttachmentListView(
                  items: _allAttachments,
                  showRemoveButton: true,
                  accentColor: widget.accentColor,
                  onRemove: _handleRemove,
                ),
              ),
            ],
            SizedBox(height: 20.h),
            SizedBox(
              height: 56.h,
              width: double.infinity,
              child: Builder(
                builder: (context) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11.r),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.accentColor,
                          Color.alphaBlend(
                            Colors.black.withValues(alpha: 0.08),
                            widget.accentColor,
                          ),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.accentColor.withValues(alpha: 0.4),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor:
                            const WidgetStatePropertyAll(Colors.transparent),
                        foregroundColor:
                            const WidgetStatePropertyAll(Colors.white),
                        elevation: const WidgetStatePropertyAll(0),
                        shadowColor:
                            const WidgetStatePropertyAll(Colors.transparent),
                        overlayColor: WidgetStatePropertyAll(
                            Colors.white.withValues(alpha: 0.16)),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        textStyle: WidgetStatePropertyAll(
                          TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final amount = double.parse(amountController.text);
                          final description = descriptionController.text;

                          if (widget.transactionCompleteEntity != null) {
                            context.read<TransactionCubit>().updateTransaction(
                                  id: widget.transactionCompleteEntity!
                                      .transaction.clientId,
                                  amount: amount,
                                  description: description,
                                  datetime: date,
                                  intent: _selectedIntent,
                                  categoryIds: selectedCategory != null
                                      ? [selectedCategory!.clientId]
                                      : null,
                                  walletClientId: selectedWallet?.clientId,
                                  partyClientId: selectedParty?.clientId,
                                  groupClientId: selectedGroup?.clientId,
                                  attachedFilePaths: attachedFilePaths,
                                  recurrence: _extras.recurrence,
                                  clearRecurrence: _extras.clearRecurrence,
                                  isRefund: _extras.refundUpdate,
                                  refundOfClientId: _extras.refundOfClientId,
                                );
                            // Navigation handled by BlocListener
                          } else {
                            if (selectedWallet == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(LocaleKeys.pleaseSelectWallet),
                                ),
                              );
                              return;
                            }

                            context.read<TransactionCubit>().addTransaction(
                                  amount: amount,
                                  description: description,
                                  type: widget.transactionType,
                                  intent: _selectedIntent,
                                  datetime: date,
                                  walletClientId: selectedWallet!.clientId,
                                  categoryIds: selectedCategory != null
                                      ? [selectedCategory!.clientId]
                                      : [],
                                  partyClientId: selectedParty?.clientId,
                                  groupClientId: selectedGroup?.clientId,
                                  withoutGroup: selectedGroup == null,
                                  attachedFilePaths: attachedFilePaths,
                                  recurrence: _extras.recurrence,
                                  isRefund: _extras.isRefund,
                                  refundOfClientId: _extras.refundOfClientId,
                                );
                            // Navigation handled by BlocListener
                          }
                        }
                      },
                      child: Row(
                        spacing: 8.w,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.transactionType == TransactionType.income
                                ? LocaleKeys.transactionRecordIncome.tr()
                                : LocaleKeys.transactionRecordExpenses.tr(),
                          ),
                          SvgPicture.asset(
                            Assets.images.add,
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
