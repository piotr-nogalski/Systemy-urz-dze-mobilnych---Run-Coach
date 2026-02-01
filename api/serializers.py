from rest_framework import serializers
from django.contrib.auth import get_user_model
from .models import TrainingPlan

User = get_user_model()

class UserSerializer(serializers.ModelSerializer):
    coach_name = serializers.ReadOnlyField(source='coach.username')
    
    class Meta:
        model = User
        fields = [
            'id', 'username', 'first_name', 'last_name', 'email', 
            'role', 'total_points', 'current_streak', 'coach', 'coach_name'
        ]

class ChangePasswordSerializer(serializers.Serializer):
    old_password = serializers.CharField(required=True)
    new_password = serializers.CharField(required=True)

class TrainingPlanSerializer(serializers.ModelSerializer):
    coach_name = serializers.ReadOnlyField(source='coach.username')
    # Kluczowe pole: pozwala wyświetlić na kafelku imię ucznia
    runner_name = serializers.ReadOnlyField(source='runner.username')
    
    class Meta:
        model = TrainingPlan
        fields = '__all__'
        read_only_fields = ['coach', 'status', 'runner_feeling']

class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True)

    class Meta:
        model = User
        fields = ['username', 'password', 'email', 'role']

    def create(self, validated_data):
        role = validated_data.get('role', 'RUNNER')
        # Trener musi być aktywowany przez admina
        is_active = True if role == 'RUNNER' else False
        
        return User.objects.create_user(
            username=validated_data['username'],
            email=validated_data.get('email'),
            password=validated_data['password'],
            role=role,
            is_active=is_active
        )