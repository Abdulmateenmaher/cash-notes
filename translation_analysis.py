#!/usr/bin/env python3
"""
Translation Key Analysis Script
This script analyzes translation keys used in the codebase vs defined in app_localizations.dart
"""

import re
import os
from pathlib import Path

def extract_keys_from_search_results():
    """Extract translation keys from the grep search results"""
    
    # Based on the search results, here are all the translation keys used:
    used_keys = {
        # From search results analysis
        'loading', 'welcome_message', 'restore_item', 'restore_confirm', 'cancel', 'restore',
        'item_restored_success', 'restore_failed', 'permanent_delete', 'permanent_delete_confirm',
        'cannot_be_undone', 'delete_failed', 'no_deleted_items', 'items_will_appear_here',
        'trash', 'accounts', 'categories', 'expenses', 'income', 'statistics', 'export_data',
        'export_settings', 'exporting_data', 'export_success', 'file_saved_to', 'open_folder',
        'export_failed', 'feature_coming_soon', 'select_currency', 'select_calendar',
        'select_language', 'settings', 'theme', 'dark_mode', 'light_mode', 'system_theme',
        'manage_categories', 'currency', 'calendar', 'language', 'about', 'version',
        'description', 'upcoming', 'backup', 'auto_backup', 'data_sync', 'security',
        'financial_reports', 'budget_planning', 'biometric_not_available',
        'pattern_set_success', 'pattern_removed', 'biometric_lock', 'use_fingerprint_face',
        'pattern_lock', 'pattern_set', 'pattern_not_set', 'recommended_settings',
        'lock_on_resume', 'require_auth_return', 'lock_after_timeout', 'auto_lock_inactive',
        'export_options', 'export_format', 'pdf', 'excel', 'csv', 'json', 'data_range',
        'all_data', 'last_month', 'last_quarter', 'last_year', 'custom',
        'compliance_export', 'compliance_export_description', 'enterprise_features',
        'encrypted_export', 'encrypted_export_description', 'include_audit_trail',
        'audit_trail_description', 'require_approval', 'approval_required_description',
        'export_destination', 'downloads', 'cloud_storage', 'enterprise_drive',
        'detailed_compliance_report', 'detailed_compliance_description', 'auto_export',
        'enable_auto_export', 'auto_export_description', 'schedule', 'daily', 'weekly',
        'monthly', 'quarterly', 'account', 'all_accounts', 'select_range', 'selected_range',
        'date_from', 'date_to', 'clear_date_filter', 'total_income', 'transactions',
        'no_data', 'monthly_trend', 'income_details', 'delete', 'delete_income_confirm',
        'delete_income', 'amount', 'date', 'account_credited', 'title', 'please_enter',
        'please_select', 'invalid_amount', 'amount_greater_zero', 'add_new_account',
        'add_account', 'name', 'initial_amount', 'add_new_category', 'icon', 'add_category',
        'add', 'account_debited', 'expense_details', 'select_icon', 'add_expense',
        'edit_expense', 'edit_category', 'select_category', 'delete_category_confirm',
        'category_details', 'category_id', 'total_balance', 'credited', 'debited',
        'transaction_history', 'no_transactions', 'edit_account', 'initial_balance',
        'delete_account', 'delete_account_confirm', 'select_date', 'start_date',
        'select_start_date', 'end_date', 'select_end_date', 'ok', 'enter_new_pin',
        'enter_pin', 'confirm_pin', 'pin_set_success', 'pins_dont_match', 'incorrect_pin',
        'set_pin', 'unlock', 'draw_pattern', 'enter_pattern', 'pattern_too_short',
        'clear', 'confirm', 'use_alternative', 'filter_by_time', 'today', 'week',
        'this_week', 'this_month', 'this_year', 'custom_range', 'all', 'total_expenses',
        'spent', 'remaining', 'no_expenses', 'no_income', 'tap_add_first', 'error',
        'retry', 'view_details', 'total', 'select_date_range', 'date_range',
        'expense_by_category', 'income_by_category', 'all_expenses',
        'select_account_filter', 'lock_settings', 'enable_lock', 'require_authentication',
        'lock_type', 'none', 'pin', 'pattern', 'biometric', 'too_many_failed_attempts',
        'biometric_error', 'locked_out_for', 'incorrect_pattern', 'timeout_duration',
        'set_timeout_duration', 'max_failed_attempts', 'set_max_failed_attempts',
        'lockout_duration', 'set_lockout_duration', 'attempts', 'minute', 'minutes',
        'hour', 'hours', 'something_went_wrong', 'home', 'dashboard', 'reports', 'profile',
        'confirm_delete', 'delete_expense_confirm', 'language_restart', 'current_balance',
        'all_accounts', 'backup_restore', 'security_settings', 'export_import', 'see_more',
        'total_debited', 'local_storage', 'import_settings', 'rtl_support', 'ltr_support',
        'text_direction', 'file_location', 'gregorian', 'shamsi_solar', 'hijri_lunar',
        
        # Additional keys found in security screens
        'settings_saved', 'error_saving_settings', 'enable_security', 'enable_security_desc',
        'lock_type_desc', 'pin_lock', 'pin_lock_desc', 'pattern_lock_desc',
        'biometric_lock_desc', 'lock_on_resume_desc', 'lock_after_timeout_desc',
        'reset_lock', 'reset_lock_desc', 'disable_security', 'disable_security_desc',
        'security_info', 'security_info_desc', 'select_timeout', 'disable_security_warning',
        'disable', 'choose_lock_type', 'setup', 'all_currencies',
        
        # Additional keys found in biometric dialog
        'locked_out_for', 'authenticate_access_app', 'biometric_not_supported',
        'no_biometric_enrolled',
        
        # Keys that might be missing
        'delete_expense', 'category', 'select_date_range'
    }
    
    return used_keys

def get_defined_keys():
    """Get all keys defined in app_localizations.dart"""
    
    # Keys from the app_localizations.dart file content provided
    english_keys = {
        'expenses', 'income', 'categories', 'accounts', 'settings', 'select_date', 'add', 'edit',
        'delete', 'update', 'save', 'cancel', 'title', 'amount', 'date', 'category', 'account',
        'currency', 'calendar', 'language', 'theme', 'dark_mode', 'light_mode', 'add_expense',
        'edit_expense', 'add_income', 'edit_income', 'add_category', 'edit_category',
        'select_category', 'select_currency', 'select_calendar', 'select_language', 'no_expenses',
        'no_income', 'no_categories', 'tap_add_first', 'please_enter', 'please_select',
        'invalid_amount', 'amount_greater_zero', 'about', 'version', 'description', 'created_by',
        'tagline', 'error', 'retry', 'auto_backup', 'data_sync', 'export_data', 'exporting_data',
        'export_success', 'export_failed', 'file_saved_to', 'open_folder', 'financial_reports',
        'budget_planning', 'lock_settings', 'enable_lock', 'require_authentication', 'lock_type',
        'none', 'pin', 'pattern', 'biometric', 'enter_pin', 'enter_new_pin', 'confirm_pin',
        'pin_set_success', 'pins_dont_match', 'incorrect_pin', 'set_pin', 'too_many_failed_attempts',
        'biometric_error', 'locked_out_for', 'incorrect_pattern', 'enterprise_features',
        'timeout_duration', 'set_timeout_duration', 'max_failed_attempts', 'set_max_failed_attempts',
        'lockout_duration', 'set_lockout_duration', 'attempts', 'minute', 'minutes', 'hour', 'hours',
        'something_went_wrong', 'loading', 'total', 'view_details', 'name', 'select_icon', 'home',
        'dashboard', 'reports', 'profile', 'confirm_delete', 'delete_expense_confirm',
        'delete_income_confirm', 'language_restart', 'expense_details', 'income_details',
        'filter_by_time', 'today', 'week', 'month', 'year', 'all', 'custom', 'select_range',
        'coming_soon', 'current_balance', 'initial_balance', 'total_balance', 'spent', 'remaining',
        'all_expenses', 'select_account_filter', 'edit_account', 'delete_account',
        'delete_account_confirm', 'debited', 'statistics', 'no_data', 'expense_by_category',
        'monthly_trend', 'this_week', 'this_month', 'this_year', 'custom_range', 'upcoming',
        'select_date_range', 'date_range', 'start_date', 'end_date', 'select_start_date',
        'select_end_date', 'ok', 'all_accounts', 'system_theme', 'backup_restore', 'security',
        'security_settings', 'biometric_lock', 'manage_categories', 'use_fingerprint_face',
        'pattern_lock', 'pattern_set', 'pattern_not_set', 'pattern_set_success', 'pattern_removed',
        'draw_pattern', 'enter_pattern', 'pattern_too_short', 'set_pattern', 'unlock', 'clear',
        'confirm', 'biometric_not_available', 'authenticate_access_app', 'recommended_settings',
        'lock_on_resume', 'require_auth_return', 'lock_after_timeout', 'auto_lock_inactive',
        'export_import', 'see_more', 'total_income', 'income_by_category', 'total_debited',
        'export_settings', 'export_format', 'export_options', 'data_range', 'all_data',
        'last_month', 'last_quarter', 'last_year', 'compliance_export',
        'compliance_export_description', 'encrypted_export', 'encrypted_export_description',
        'include_audit_trail', 'include_audit_trail_description', 'require_approval',
        'require_approval_description', 'export_destination', 'cloud_storage', 'local_storage',
        'enterprise_drive', 'detailed_compliance_report', 'detailed_compliance_report_description',
        'auto_export', 'enable_auto_export', 'auto_export_description', 'import_settings',
        'add_account', 'welcome_message', 'account_credited', 'credited', 'transaction_history',
        'no_transactions', 'transactions', 'total_expenses', 'feature_coming_soon', 'rtl_support',
        'ltr_support', 'text_direction', 'trash', 'restore_item', 'restore_confirm', 'restore',
        'item_restored_success', 'restore_failed', 'permanent_delete', 'permanent_delete_confirm',
        'cannot_be_undone', 'item_deleted_success', 'delete_failed', 'no_deleted_items',
        'items_will_appear_here', 'selected_range', 'clear_date_filter', 'date_from', 'date_to',
        'file_location', 'pdf', 'excel', 'csv', 'gregorian', 'shamsi_solar', 'hijri_lunar',
        'schedule', 'audit_trail_description', 'approval_required_description',
        'detailed_compliance_description'
    }
    
    return english_keys

def analyze_missing_keys():
    """Analyze which keys are missing from the defined translations"""
    
    used_keys = extract_keys_from_search_results()
    defined_keys = get_defined_keys()
    
    missing_keys = used_keys - defined_keys
    extra_keys = defined_keys - used_keys
    
    print("=== TRANSLATION KEY ANALYSIS ===\n")
    
    print(f"Total keys used in codebase: {len(used_keys)}")
    print(f"Total keys defined in app_localizations.dart: {len(defined_keys)}")
    print(f"Missing keys (used but not defined): {len(missing_keys)}")
    print(f"Extra keys (defined but not used): {len(extra_keys)}")
    
    print("\n=== MISSING KEYS (need to be added to app_localizations.dart) ===")
    if missing_keys:
        for key in sorted(missing_keys):
            print(f"  • {key}")
    else:
        print("  None - all used keys are defined!")
    
    print("\n=== EXTRA KEYS (defined but not used in codebase) ===")
    if extra_keys:
        for key in sorted(extra_keys):
            print(f"  • {key}")
    else:
        print("  None - all defined keys are used!")
    
    return missing_keys, extra_keys

if __name__ == "__main__":
    missing_keys, extra_keys = analyze_missing_keys()
    
    # Save results to files
    with open("missing_keys.txt", "w") as f:
        for key in sorted(missing_keys):
            f.write(f"{key}\n")
    
    with open("extra_keys.txt", "w") as f:
        for key in sorted(extra_keys):
            f.write(f"{key}\n")
    
    print(f"\nResults saved to missing_keys.txt and extra_keys.txt")