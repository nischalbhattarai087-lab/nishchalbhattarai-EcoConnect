from django.db import models
from django.conf import settings

class Item(models.Model):
    LISTING_TYPES = [('sell', 'Sell'), ('borrow', 'Borrow'),
                     ('exchange', 'Exchange'), ('donate', 'Donate')]
    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='items')
    title = models.CharField(max_length=150)
    description = models.TextField(blank=True)
    price = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    listing_type = models.CharField(max_length=10, choices=LISTING_TYPES)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.title