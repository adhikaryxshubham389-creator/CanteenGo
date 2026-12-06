# Run this file with `python manage.py shell < seed.py`.
# The maintained seed command creates Nepalese canteen menu items priced in NPR.
from django.core.management import call_command
call_command('seed_data')
