# Missing Translation Keys - Summary

## Overview
I have completed a comprehensive analysis of your Cash Notes Flutter project and found **43 translation keys** that are used in the codebase but are **NOT defined** in `lib/core/localization/app_localizations.dart`.

## The Problem
You mentioned examples like `require_auth_return` and `auto_lock_inactive` - these are actually **defined** in your file (lines 215 and 217), but there are many other missing keys that will cause the app to display raw key names instead of proper translations.

## Key Statistics
- **Total keys used in codebase**: 266
- **Total keys defined in app_localizations.dart**: 239  
- **Missing keys (used but not defined)**: 43 ❌
- **Extra keys (defined but not used)**: 16 ⚠️

## Files Created
1. **`TRANSLATION_ANALYSIS_REPORT.md`** - Detailed analysis report
2. **`missing_keys.txt`** - List of 43 missing translation keys
3. **`extra_keys.txt`** - List of 16 unused translation keys  
4. **`app_localizations_updated.dart`** - Complete updated file with all missing keys added

## Most Critical Missing Keys
The following keys are actively used in security screens and will cause issues:

### Security & Authentication (High Priority)
- `enable_security` / `enable_security_desc`
- `disable_security` / `disable_security_desc` / `disable_security_warning`
- `biometric_lock_desc` / `biometric_not_supported`
- `pin_lock` / `pin_lock_desc`
- `pattern_lock_desc`
- `lock_type_desc` / `lock_on_resume_desc` / `lock_after_timeout_desc`
- `reset_lock` / `reset_lock_desc`
- `security_info` / `security_info_desc`
- `settings_saved` / `error_saving_settings`

### UI & Form Elements (High Priority)
- `account_debited` - Used in expense details
- `add_new_account` / `add_new_category` - Used in add/edit screens
- `category_details` / `category_id` - Used in category screens
- `delete_expense` / `delete_income` / `delete_category_confirm` - Used in delete dialogs
- `icon` / `initial_amount` - Used in form labels

### Export & Schedule (Medium Priority)
- `downloads` - Export destination option
- `json` - Export format option
- `daily` / `weekly` / `monthly` / `quarterly` - Schedule options

## How to Fix

### Option 1: Use the Complete Updated File (Recommended)
Replace your `lib/core/localization/app_localizations.dart` with the content from `app_localizations_updated.dart`. This file contains:
- ✅ All 239 existing translation keys
- ✅ All 43 missing translation keys added
- ✅ Proper translations in English, Dari (_dari), and Pashto (_pashto)
- ✅ Same code structure and functionality

### Option 2: Manual Addition
If you prefer to manually add only the missing keys, add these 43 keys to your existing file:

```
// Add these to _english, _dari, and _pashto maps:
'account_debited', 'add_new_account', 'add_new_category', 'all_currencies', 'backup',
'biometric_lock_desc', 'biometric_not_supported', 'category_details', 'category_id',
'choose_lock_type', 'daily', 'delete_category_confirm', 'delete_expense', 'delete_income',
'disable', 'disable_security', 'disable_security_desc', 'disable_security_warning',
'downloads', 'enable_security', 'enable_security_desc', 'error_saving_settings', 'icon',
'initial_amount', 'json', 'lock_after_timeout_desc', 'lock_on_resume_desc', 'lock_type_desc',
'monthly', 'no_biometric_enrolled', 'pattern_lock_desc', 'pin_lock', 'pin_lock_desc',
'quarterly', 'reset_lock', 'reset_lock_desc', 'security_info', 'security_info_desc',
'select_timeout', 'settings_saved', 'setup', 'use_alternative', 'weekly'
```

## Impact of Not Fixing
Without these translations, users will see:
- Raw key names like "enable_security" instead of "Enable Security"
- Broken security screens and dialogs
- Missing labels in forms and export options
- Poor user experience in Dari and Pashto languages

## Next Steps
1. **Backup** your current `app_localizations.dart` file
2. **Replace** it with the content from `app_localizations_updated.dart`
3. **Test** the application to ensure all translations work correctly
4. **Run** the app in all three languages (English, Dari, Pashto)

The updated file maintains full compatibility with your existing code while adding all the missing translations for a complete multilingual experience.