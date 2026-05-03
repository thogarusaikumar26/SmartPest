from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.parsers import MultiPartParser
from django.conf import settings
from .inference import predict_from_path
import os
import uuid


class PestDetectionView(APIView):
    parser_classes = [MultiPartParser]

    def post(self, request):
        image_file = request.FILES.get("image")
        if not image_file:
            return Response({"error": "No image uploaded"}, status=400)

        # Create media folder if missing
        os.makedirs(settings.MEDIA_ROOT, exist_ok=True)

        # Save file
        filename = f"{uuid.uuid4().hex}.jpg"
        save_path = os.path.join(settings.MEDIA_ROOT, filename)
        with open(save_path, "wb+") as f:
            for chunk in image_file.chunks():
                f.write(chunk)

        # Run inference (YOLO crop + ensemble)
        result = predict_from_path(save_path)

        # ⚠ Convert WindowsPath to string
        annotated_path = result["annotated_image"]
        annotated_path_str = str(annotated_path)

        # Replace original with YOLO annotated image
        relative_path = annotated_path_str.replace(str(settings.MEDIA_ROOT), settings.MEDIA_URL)

        # Build absolute URL
        server_ip = "192.168.1.5"
        absolute_url = f"http://{server_ip}:8000{relative_path}"

        # Update final JSON
        result.update({
            "image_path": relative_path,
            "image_url": absolute_url
        })

        return Response(result, status=200)
