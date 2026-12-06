try:
    import mssql_django
    print("mssql_django imported successfully")
    print(mssql_django.__version__)
except ImportError as e:
    print(f"mssql_django import failed: {e}")