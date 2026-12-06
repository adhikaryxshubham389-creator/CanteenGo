import pkg_resources
for dist in pkg_resources.working_set:
    if 'mssql' in dist.project_name.lower() or 'mssql' in dist.key.lower():
        print(f"{dist.project_name}=={dist.version} -> {dist.location}")