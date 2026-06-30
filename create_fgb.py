import geopandas as gpd

# Path to the source GeoParquet file
parquet_file = r"C:\Users\User\PythonProjects\agentic_geospatial\data\mini_rome.parquet"

# Path to the output FlatGeobuf file
fgb_file = "mini_rome.fgb"

print(f"Loading GeoParquet: {parquet_file}")
gdf = gpd.read_parquet(parquet_file)

print(f"Data loaded successfully. Found {len(gdf)} records.")

print(f"Converting to FlatGeobuf: {fgb_file}")
# FlatGeobuf is supported directly by GeoPandas via the Fiona engine
gdf.to_file(fgb_file, driver="FlatGeobuf")

print("Conversion complete!")
