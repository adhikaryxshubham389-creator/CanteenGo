from accounts.models import User
users = User.objects.all().values('email', 'full_name', 'role')
print("Existing users in database:")
for u in users:
    print(f"  {u['email']} - {u['full_name']} - {u['role']}")
