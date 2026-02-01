from rest_framework import viewsets, status
from rest_framework.views import APIView
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import AllowAny, IsAuthenticated
from django.utils import timezone
from datetime import timedelta
from django.contrib.auth import get_user_model
from django.db.models import Q # POTRZEBNE DO ZAAWANSOWANEGO FILTROWANIA
from .models import TrainingPlan, LoyaltyLog
from .serializers import TrainingPlanSerializer, UserSerializer, RegisterSerializer, ChangePasswordSerializer

User = get_user_model()

# ... (RegisterView bez zmian) ...
class RegisterView(APIView):
    permission_classes = [AllowAny]
    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        if serializer.is_valid():
            user = serializer.save()
            msg = "Konto utworzone." + (" Czekaj na akceptację." if user.role == 'COACH' else "")
            return Response({"message": msg}, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=400)

class UserViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = User.objects.all()
    serializer_class = UserSerializer
    permission_classes = [IsAuthenticated]

    # ... (metody me, update_profile, change_password, my_students - BEZ ZMIAN) ...
    @action(detail=False, methods=['get'])
    def me(self, request): return Response(self.get_serializer(request.user).data)
    
    @action(detail=False, methods=['put'])
    def update_profile(self, request):
        u = request.user; d = request.data
        if 'first_name' in d: u.first_name = d['first_name']
        if 'last_name' in d: u.last_name = d['last_name']
        if 'email' in d: u.email = d['email']
        u.save(); return Response(self.get_serializer(u).data)

    @action(detail=False, methods=['post'])
    def change_password(self, request):
        s = ChangePasswordSerializer(data=request.data)
        if s.is_valid():
            u = request.user
            if not u.check_password(s.data['old_password']): return Response({'old_password': ['Błąd']}, 400)
            u.set_password(s.data['new_password']); u.save()
            return Response({'message': 'OK'})
        return Response(s.errors, 400)

    @action(detail=False, methods=['get'])
    def my_students(self, request):
        if request.user.role != 'COACH': return Response({'error': 'Tylko trener'}, 403)
        return Response(self.get_serializer(User.objects.filter(coach=request.user), many=True).data)

    # --- POPRAWKA 1: UKRYCIE ADMINA ---
    @action(detail=False, methods=['get'])
    def all_runners(self, request):
        if request.user.role != 'COACH':
            return Response({'error': 'Tylko dla trenerów'}, status=403)
        # Wykluczamy superusera (admina) i staff
        runners = User.objects.filter(role='RUNNER', is_superuser=False, is_staff=False)
        return Response(self.get_serializer(runners, many=True).data)

    # ... (assign_student, remove_student - BEZ ZMIAN) ...
    @action(detail=True, methods=['post'])
    def assign_student(self, request, pk=None):
        runner = User.objects.get(pk=pk); runner.coach = request.user; runner.save()
        return Response({'message': 'OK'})

    @action(detail=True, methods=['post'])
    def remove_student(self, request, pk=None):
        try:
            runner = User.objects.get(pk=pk)
            if runner.coach == request.user:
                runner.coach = None; runner.save()
                return Response({'message': 'Usunięto'})
            return Response({'error': 'To nie Twój student'}, 400)
        except: return Response({'error': '404'}, 404)

    # --- POPRAWKA WYKRESU (AGREGACJA DAT W BACKENDZIE) ---
    @action(detail=False, methods=['get'])
    def stats(self, request):
        target = request.query_params.get('user_id')
        user = request.user
        if target and user.role == 'COACH':
            try: user = User.objects.get(pk=target)
            except: return Response({'error': '404'}, 404)

        # Pobieramy tylko ZALICZONE (DONE)
        completed = TrainingPlan.objects.filter(runner=user, status='DONE').order_by('date')
        
        # Agregacja w Pythonie (sumujemy dystans z tego samego dnia)
        data_map = {}
        for t in completed:
            d_str = t.date.strftime("%Y-%m-%d")
            data_map[d_str] = data_map.get(d_str, 0.0) + t.distance_km
            
        # Konwersja na listę posortowaną
        chart_data = [{'date': k, 'km': v} for k, v in data_map.items()]
        total = sum(data_map.values())
            
        return Response({'total_km': total, 'chart_data': chart_data})


class TrainingPlanViewSet(viewsets.ModelViewSet):
    serializer_class = TrainingPlanSerializer
    permission_classes = [IsAuthenticated]

    # --- POPRAWKA 2: FILTROWANIE TRENINGÓW ---
    def get_queryset(self):
        user = self.request.user
        
        # Filtr po user_id (np. Trener wchodzi w kalendarz ucznia)
        target_user_id = self.request.query_params.get('user_id')
        if target_user_id and user.role == 'COACH':
             return TrainingPlan.objects.filter(runner_id=target_user_id)
             
        if user.role == 'COACH':
            # Trener widzi TYLKO treningi swoich AKTUALNYCH uczniów oraz swoje własne.
            # Jeśli uczeń został usunięty (runner.coach != user), trening znika z widoku trenera.
            return TrainingPlan.objects.filter(
                Q(runner__coach=user) | Q(runner=user)
            ).distinct()
        
        # Biegacz widzi swoje
        return TrainingPlan.objects.filter(runner=user)

    # ... (Create i Complete BEZ ZMIAN - skopiuj z poprzedniego prompta) ...
    def create(self, request, *args, **kwargs):
        data = request.data.copy()
        recurrence = data.pop('recurrence', 'NONE') 
        count = int(data.pop('recurrence_count', 1))
        start_date = timezone.datetime.strptime(data['date'], '%Y-%m-%d').date()
        created = []
        for i in range(count):
            new_date = start_date
            if recurrence == 'WEEKLY': new_date += timedelta(weeks=i)
            elif recurrence == 'DAILY': new_date += timedelta(days=i)
            elif recurrence == 'MONTHLY': new_date += timedelta(days=i*30)
            
            coach = request.user
            runner_id = data.get('runner_id')
            if request.user.role == 'RUNNER': runner = request.user; coach = request.user 
            else: 
                if not runner_id: runner = request.user
                else: runner = User.objects.get(pk=runner_id)

            t = TrainingPlan.objects.create(
                coach=coach, runner=runner, date=new_date, title=data['title'],
                description=data.get('description', ''), distance_km=data.get('distance_km', 0),
                pace=data.get('pace', ''), status='PLANNED'
            )
            created.append(t)
            if recurrence == 'NONE': break
        return Response({'message': 'OK'}, 201)

    @action(detail=True, methods=['post'])
    def complete(self, request, pk=None):
        t = self.get_object()
        if t.status == 'DONE': return Response({'error': 'Już zaliczone'}, 400)
        t.status = 'DONE'; t.runner_feeling = request.data.get('feeling', 3); t.save()
        
        u = t.runner; today = timezone.now().date(); yest = today - timedelta(days=1)
        if u.last_training_date == yest: u.current_streak += 1
        elif u.last_training_date != today: u.current_streak = 1
        
        p = 10 * u.current_streak; u.total_points += p; u.last_training_date = today; u.save()
        LoyaltyLog.objects.create(user=u, points=p)
        return Response({'message': 'OK'})