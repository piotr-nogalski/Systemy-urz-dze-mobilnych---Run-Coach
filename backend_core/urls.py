from django.contrib import admin
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from rest_framework_simplejwt.views import TokenObtainPairView

# Dodałem RegisterView do importu
from api.views import UserViewSet, TrainingPlanViewSet, RegisterView 

# Konfiguracja routera
router = DefaultRouter()
router.register(r'users', UserViewSet)
router.register(r'trainings', TrainingPlanViewSet, basename='training')

urlpatterns = [
    path('admin/', admin.site.urls),
    
    # Auth (Logowanie i Rejestracja)
    path('api/login/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('api/register/', RegisterView.as_view(), name='auth_register'),
    
    # Reszta API
    path('api/', include(router.urls)),
]