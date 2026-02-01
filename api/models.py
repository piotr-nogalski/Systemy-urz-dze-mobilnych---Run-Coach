from django.db import models
from django.contrib.auth.models import AbstractUser

class User(AbstractUser):
    ROLE_CHOICES = (('COACH', 'Trener'), ('RUNNER', 'Biegacz'))
    role = models.CharField(max_length=10, choices=ROLE_CHOICES, default='RUNNER')
    
    # System lojalnościowy (tylko dla biegacza)
    total_points = models.IntegerField(default=0)
    current_streak = models.IntegerField(default=0)
    last_training_date = models.DateField(null=True, blank=True)
    
    # Relacja: Trener ma wielu biegaczy. Biegacz ma jednego trenera.
    # Używamy related_name, żeby łatwo pobierać: coach.students.all()
    coach = models.ForeignKey('self', null=True, blank=True, on_delete=models.SET_NULL, related_name='students')

class TrainingPlan(models.Model):
    STATUS_CHOICES = (('PLANNED', 'Zaplanowany'), ('DONE', 'Wykonany'))
    
    coach = models.ForeignKey(User, on_delete=models.CASCADE, related_name='created_plans')
    runner = models.ForeignKey(User, on_delete=models.CASCADE, related_name='assigned_plans')
    date = models.DateField()
    title = models.CharField(max_length=100)
    description = models.TextField()
    
    # NOWE POLA
    distance_km = models.FloatField(default=0.0) # np. 5.5
    pace = models.CharField(max_length=10, default="0:00") # np. "5:30"
    
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='PLANNED')
    runner_feeling = models.IntegerField(null=True, blank=True)

class LoyaltyLog(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    points = models.IntegerField()
    date = models.DateTimeField(auto_now_add=True)