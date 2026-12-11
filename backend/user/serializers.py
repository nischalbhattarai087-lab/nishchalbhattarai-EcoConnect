from django.contrib.auth import get_user_model
from rest_framework import serializers
from .models import Profile

User = get_user_model()

class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    phone = serializers.CharField(write_only=True, required=False, allow_blank=True)
    location = serializers.CharField(write_only=True, required=False, allow_blank=True)

    class Meta:
        model = User
        fields = ('id', 'username', 'first_name', 'email', 'password', 'phone', 'location')
        extra_kwargs = {'email': {'required': True}}

    def validate_email(self, value):
        if User.objects.filter(email__iexact=value).exists():
            raise serializers.ValidationError('This email is already registered.')
        return value

    def create(self, validated_data):
        phone = validated_data.pop('phone', '')
        location = validated_data.pop('location', '')
        user = User.objects.create_user(**validated_data)
        Profile.objects.create(user=user, phone=phone, location=location)
        return user

class UserSerializer(serializers.ModelSerializer):
    phone = serializers.SerializerMethodField()
    location = serializers.SerializerMethodField()
    role = serializers.SerializerMethodField()

    class Meta:
        model = User
        fields = ('id', 'username', 'first_name', 'email', 'phone', 'location', 'role')

    def get_phone(self, obj):
        p = getattr(obj, 'profile', None)
        return p.phone if p else ''

    def get_location(self, obj):
        p = getattr(obj, 'profile', None)
        return p.location if p else ''

    def get_role(self, obj):
        return 'admin' if obj.is_staff else 'user'