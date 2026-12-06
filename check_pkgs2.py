import pkg_resources
for dist in pkg_resources.working_set:
    if 'mssql' in dist.project_name.lower():
        print(dist.project_name, dist.version)