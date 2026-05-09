# Excluded Data

This public repository intentionally excludes several files from the local `Github code and data` folder.

## Not Uploaded

- `Github code and data/range_data_raw.nc`
  - excluded per project request
- `Github code and data/level4/`
  - excluded per project request
- `Github code and data/cell_native_region_species_list.csv`
  - excluded because the file is about 118 MB and exceeds GitHub's standard file size limit
- `Github code and data/metadata_raw.csv`
  - excluded to keep this repository focused on the code portion
- `Github code and data/Suppliment tables Gather.xlsx`
  - excluded to keep this repository focused on the code portion

## Reproducibility Note

Several scripts in `Github code and data/` expect input files to sit beside the scripts in the original folder layout. To rerun the pipeline end-to-end, place the required data files back into the same relative paths locally.
