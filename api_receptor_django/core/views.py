from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from .serializers import DepartmentSerializer, JobSerializer, HiredEmployeeSerializer

class DataReceiverView(APIView):

    serializers_map = {
        'departments': DepartmentSerializer,
        'jobs': JobSerializer,
        'hired_employees': HiredEmployeeSerializer,
    }

    def post(self, request):
        table_name = request.data.get('table')
        records = request.data.get('records')

        # Validar que envían tabla y registros
        if not table_name or not records:
            return Response({"error": "Falta 'table' o 'records' en la solicitud"}, status=status.HTTP_400_BAD_REQUEST)

        # Validar tabla válida
        if table_name not in self.serializers_map:
            return Response({"error": "Tabla no válida"}, status=status.HTTP_400_BAD_REQUEST)

        serializer_class = self.serializers_map[table_name]
        serializer = serializer_class(data=records, many=True)

        # Validar datos
        if serializer.is_valid():
            serializer.save()
            return Response({"message": f"{len(records)} registros insertados en {table_name}"}, status=status.HTTP_201_CREATED)
        else:
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
