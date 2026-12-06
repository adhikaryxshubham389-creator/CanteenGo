from rest_framework import status
from rest_framework.decorators import api_view, permission_classes
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import logout as django_logout

from .models import User
from .serializers import (
    UserRegistrationSerializer,
    UserLoginSerializer,
    UserSerializer,
    UserProfileSerializer,
    AuthResponseSerializer,
    ChangePasswordSerializer,
)


def get_tokens_for_user(user):
    """Generate JWT tokens for a user."""
    refresh = RefreshToken.for_user(user)
    return {
        'access': str(refresh.access_token),
        'refresh': str(refresh),
    }


@api_view(['POST'])
@permission_classes([AllowAny])
def register(request):
    """Register a new user."""
    serializer = UserRegistrationSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.save()
        tokens = get_tokens_for_user(user)
        return Response({
            'success': True,
            'access': tokens['access'],
            'refresh': tokens['refresh'],
            'user': UserSerializer(user).data,
            'message': 'Registration successful.',
        }, status=status.HTTP_201_CREATED)
    return Response({
        'success': False,
        'message': 'Registration failed.',
        'errors': serializer.errors,
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['POST'])
@permission_classes([AllowAny])
def login(request):
    """Authenticate user and return JWT tokens."""
    serializer = UserLoginSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.validated_data['user']
        tokens = get_tokens_for_user(user)
        return Response({
            'success': True,
            'access': tokens['access'],
            'refresh': tokens['refresh'],
            'user': UserSerializer(user).data,
            'message': 'Login successful.',
        }, status=status.HTTP_200_OK)
    return Response({
        'success': False,
        'message': serializer.errors.get('non_field_errors', ['Invalid credentials'])[0]
        if serializer.errors.get('non_field_errors')
        else 'Invalid email or password.',
    }, status=status.HTTP_401_UNAUTHORIZED)


@api_view(['POST'])
@permission_classes([AllowAny])
def token_refresh(request):
    """Refresh access token using refresh token."""
    from rest_framework_simplejwt.serializers import TokenRefreshSerializer
    from rest_framework_simplejwt.exceptions import TokenError

    serializer = TokenRefreshSerializer(data=request.data)
    try:
        is_valid = serializer.is_valid()
    except TokenError:
        # A rotated/blacklisted or malformed token must be a clean 401,
        # never an unhandled server error.
        is_valid = False
    if is_valid:
        payload = {
            'success': True,
            'access': serializer.validated_data.get('access'),
            'message': 'Token refreshed.',
        }
        # When refresh-token rotation is enabled the server issues a new
        # refresh token and blacklists the old one. It must be returned to the
        # client, otherwise the next refresh would use a blacklisted token.
        if serializer.validated_data.get('refresh'):
            payload['refresh'] = serializer.validated_data['refresh']
        return Response(payload, status=status.HTTP_200_OK)
    return Response({
        'success': False,
        'message': 'Invalid or expired refresh token.',
    }, status=status.HTTP_401_UNAUTHORIZED)


@api_view(['GET'])
@permission_classes([IsAuthenticated])
def profile(request):
    """Get current user profile."""
    serializer = UserSerializer(request.user)
    return Response({
        'success': True,
        'user': serializer.data,
    }, status=status.HTTP_200_OK)


@api_view(['PATCH'])
@permission_classes([IsAuthenticated])
def update_profile(request):
    """Update current user profile."""
    serializer = UserProfileSerializer(
        request.user, data=request.data, partial=True
    )
    if serializer.is_valid():
        serializer.save()
        return Response({
            'success': True,
            'user': UserSerializer(request.user).data,
            'message': 'Profile updated successfully.',
        }, status=status.HTTP_200_OK)
    return Response({
        'success': False,
        'message': 'Profile update failed.',
        'errors': serializer.errors,
    }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def logout(request):
    """Logout user (blacklist refresh token when one is supplied)."""
    try:
        refresh_token = request.data.get('refresh')
        if refresh_token:
            from rest_framework_simplejwt.exceptions import TokenError
            try:
                token = RefreshToken(refresh_token)
                token.blacklist()
            except TokenError:
                # Already expired/blacklisted: logging out is still a success
                # from the client's point of view.
                pass
        django_logout(request)
        return Response({
            'success': True,
            'message': 'Logged out successfully.',
        }, status=status.HTTP_200_OK)
    except Exception:
        return Response({
            'success': False,
            'message': 'Logout failed.',
        }, status=status.HTTP_400_BAD_REQUEST)


@api_view(['POST'])
@permission_classes([IsAuthenticated])
def change_password(request):
    serializer = ChangePasswordSerializer(data=request.data, context={'request': request})
    if not serializer.is_valid():
        return Response({'success': False, 'message': 'Password change failed.', 'errors': serializer.errors},
                        status=status.HTTP_400_BAD_REQUEST)
    request.user.set_password(serializer.validated_data['new_password'])
    request.user.save(update_fields=['password'])
    return Response({'success': True, 'message': 'Password changed successfully.'},
                    status=status.HTTP_200_OK)
