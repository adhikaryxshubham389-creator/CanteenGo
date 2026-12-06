try:
    import mssql_django
    print("mssql_django imported successfully")
    print(mssql_django.__version__)
except ImportError as e:
    print(f"mssql_django not found: {e}")

try:
    import mssql
    print("mssql imported successfully")
    print(mssql.__version__)
except ImportError as e:
    print(f"mssql not found: {e}")