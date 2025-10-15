from django.urls import path
from .views import DataReceiverView

urlpatterns = [
    path('api/receive-data/', DataReceiverView.as_view(), name='receive-data'),
]
