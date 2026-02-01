from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User, TrainingPlan, LoyaltyLog

# Konfiguracja wyświetlania Użytkownika w panelu
class CustomUserAdmin(UserAdmin):
    model = User
    # Pola, które mają być widoczne na liście użytkowników
    list_display = ['username', 'email', 'role', 'total_points', 'current_streak', 'is_staff']
    # Pola, po których można filtrować (np. pokaż tylko Trenerów)
    list_filter = ['role', 'is_staff']
    
    # Dodajemy nasze niestandardowe pola do edycji użytkownika (Fieldsets)
    fieldsets = UserAdmin.fieldsets + (
        ('System Lojalnościowy i Rola', {'fields': ('role', 'total_points', 'current_streak', 'last_training_date')}),
    )
    add_fieldsets = UserAdmin.add_fieldsets + (
        (None, {'fields': ('role', 'email')}),
    )

# Rejestracja modeli
admin.site.register(User, CustomUserAdmin)
admin.site.register(TrainingPlan)
admin.site.register(LoyaltyLog)