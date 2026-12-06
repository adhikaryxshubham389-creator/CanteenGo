import pkg_resources
for dist in sorted(pkg_resources.working_set, key=lambda d: d.project_name.lower()):
    if 'mssql' in dist.project_name.lower() or 'mssql' in dist.key.lower():
        print(f"{dist.project_name}=={dist.version} at {dist.location}")