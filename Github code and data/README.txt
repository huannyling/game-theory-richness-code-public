This README.txt file was generated on 2022-02-09 by Jan Borgelt


GENERAL INFORMATION

1. Title of Dataset: Native range estimates for red-listed vascular plants

2. Author Information
	Corresponding Investigator 
		Name: Jan Borgelt
		Institution: Norwegian University of Science and Technology, Trondheim, Norway
		Email: jan.borgelt@ntnu.no

	Co-investigator 1
		Name: Jorge Sichacha-Parada
		Institution: Norwegian University of Science and Technology, Trondheim, Norway

	Co-investigator 2
		Name: Olav Skarpaas
		Institution: University of Oslo, Oslo, Norway

	Co-investigator 3
		Name: Francesca Verones
		Institution: Norwegian University of Science and Technology, Trondheim, Norway
	

3. Date of data collection: 2000-2020

4. Geographic location of data collection: Global (Terrestrial)

5. Funding sources that supported the collection of the data: Norwegian University of Science and Technology


SHARING/ACCESS INFORMATION

1. Links to other publicly accessible locations of the data: 
	https://plant-ranges.indecol.no/

2. Was data derived from another source? 
	yes
	A. If yes, list source(s): 
		Plants of the world online (https://powo.science.kew.org/)
		Global Biodiversity Information Facility (https://www.gbif.org/)
		IUCN Red List of threatened species (https://www.iucnredlist.org/)

3. Recommended citation for this dataset: Borgelt, Jan; Sicacha-Parada, Jorge; Skarpaas, Olav; Verones, Francesca (2022), Native range estimates for red-listed vascular plants, Dryad, Dataset


DATA & FILE OVERVIEW

1. Description of dataset

The dataset consists of native regions for 47,675 species retrieved from Plants of the World online and reported following the World Geopgrahpical Scheme for Recording Plant Distributions (WGSRPD), density of available native occurrence records for 30,906 species retrieved from GBIF, and standardized, large-scale Maxent range estimates for 27,208 species, highlighting environmentally suitable areas within species' native regions. All data is in 30 arc minutes spatial resolution (approx. 56 km at the equator).


2. File List: 
	File 1 Name: basic/range_data_default.nc
	File 1 Description: Best performing Maxent prediction (default Maxent output: cloglog transformed) for each species selected based on the highest harmonic mean between AUC and AUCPR, along withnumber of occurrence records per cell and rasterized native WGSRPD-regions

	File 2 Name: basic/metadata_default.csv
	File 2 Description: Assembled metadata including performance indicators for basic/range_data_default.nc

	File 3 Name: basic/range_data_raw.nc
	File 3 Description: Best performing Maxent prediction (raw Maxent output) for each species selected based on the highest harmonic mean between AUC and AUCPR, along with number of occurrence records per cell and rasterized native WGSRPD-regions

	File 4 Name: basic/metadata_raw.csv
	File 4 Description: Assembled metadata including performance indicators for basic/range_data_raw.nc

	File 5 Name: advanced/range_data_default.nc
	File 5 Description: Number of occurrence records per cell, rasterized native WGSRPD-regions, and one Maxent prediction (default Maxent output: cloglog transformed) for each occurrence data type (raw occurrence points, presence cells, thinned presence cells)

	File 6 Name: advanced/metadata_default.csv
	File 6: Description: Assembled metadata including performance indicators for advanced/range_data_default.nc

	File 7 Name: advanced/range_data_raw.nc
	File 7 Description: Number of occurrence records per cell, rasterized native WGSRPD-regions, and one Maxent prediction (raw Maxent output) for each occurrence data type (raw occurrence points, presence cells, thinned presence cells)

	File 8 Name: advanced/metadata_raw.csv
	File 8 Description: Assembled metadata including performance indicators for advanced/range_data_raw.nc

	
METHODOLOGICAL INFORMATION

Native WGSRPD-regions were retrieved from Plants of the world online, occurrence records were retrieved from the Global Biodiversity Information Facility and counted within each cell (30arcmin cellsize), geographical predictions were generated using maximum entropy modelling (Maxent) and differently treated occurrence data types (raw occurrence points, presence cells and thinned presence cells). The best performing prediction within and across data types was selected based on performance metrics.


DATA-SPECIFIC INFORMATION FOR: basic/range_data_default.nc & basic/range_data_raw.nc

1. Number of variables: 3

2. Number of cases/rows: 47675

3. Variable List: 
	Maxent prediction: Prediction for each species selected based on the highest harmonic mean between AUC and AUCPR
	Presence cells: number of occurrence records per cell
	Native regions: rasterized native WGSRPD-regions  

4. Missing data codes: 
	-999


DATA-SPECIFIC INFORMATION FOR: basic/metadata_default.csv & basic/metadata_raw.csv

1. Number of variables: 49

2. Number of cases/rows: 47675

3. Variable List: 
	speciesID: Unique identifiers for each species to link metadata and spatial data of the nc-files
	scientificname: Species name
	redlistcategory: IUCN threat level
	rank: Taxonomic rank
	family: Taxonomic family
	order: Taxonomic order
	class: Taxonomic class
	subdivision: Taxonomic subdivision
	division: Taxonomic division
	data: type of provided data at best level of detail one of Native region, Occurrence records or Maxent prediction
	moransI: Moran's Index based on the raw occurrence data
	raw.points: Number of raw occurrence points for the given species
	n.points: Number of occurrence points used for training the given model
	datatype: Data used for training the model, i.e. raw occurrence data, presence cells or thinned presence cells
	model: Model 1, Model 2 or Model 3
	settings: Best performing settings for the given model. Feature transformations out of linear, quadratic, hinge, product and threshold. Regularization multipliers out of 1,2,3,5 and 10.
	features: Selected feature transformations out of linear, quadratic, hinge, product and threshold
	rm: Selected regularization multiplier
	train.AUC: obtained AUC during model calibration
	avg.test.AUC: Average test AUC during model calibration
	var.test.AUC: Variance in testing AUC during model calibration
	avg.diff.AUC: Average difference in testing AUC during model calibration
	var.diff.AUC: Variance in testing AUC during model calibration
	avg.test.orMTP: Average proportion of testing localities with Maxent output values lower than the value associated with the training locality with the lowest value
	var.test.orMTP: Variance in proportion of testing localities with Maxent output values lower than the value associated with the training locality with the lowest value
	avg.test.or10pct: Average proportion of testing localities with Maxent output values lower than the value associated with the value that excludes the 10 percent of training localities with the lowest predicted suitability
	var.test.or10pct: Variance in proportion of testing localities with Maxent output values lower than the value associated with the value that excludes the 10 percent of training localities with the lowest predicted suitability
	cell.AUC: AUC values based on comparison to presence cells only
	cell.AUCPR: AUCPR values based on comparison to presence cells only
	cell.maxF1: Maximum F1-score based on comparison to presence cells only
	ref.AUC: AUC values based on comparison to expert-based reference range map
	ref.AUCPR: AUCPR values based on comparison to expert-based reference range map
	ref.maxF1: Maximum F1-score based on comparison to expert-based reference range map
	AICc: Corrected Akaike Information Criterion
	delta.AICc: Difference to best AICc in the same run
	parameters: Number of parameters considered in the given model
	n.variables: Number of variables considered in the given model
	variables: Variables considered in the given model
	cutoff.kappa: Threshold for converting Maxent range estimates into binary range map: Threshold that maximizes kappa
	cutoff.spec.sens: Threshold for converting Maxent range estimates into binary range map: Threshold at which sum of specificity and sensitivity is highest
	cutoff.no.omission: Threshold for converting Maxent range estimates into binary range map: Threshold allowing no omission of occurrence data
	cutoff.prevalence: Threshold for converting Maxent range estimates into binary range map: Threshold where observed and modeled prevalence are closest
	cutoff.equal.sens.spec: Threshold for converting Maxent range estimates into binary range map: Threshold where sensitivity and specificity are equal
	cutoff.sensitivity: Threshold for converting Maxent range estimates into binary range map: Threshold that maximizes sensitivity
	extent.xmin: Minimum x-value of the original study extent
	extent.xmax: Maximum x-value of the original study extent
	extent.ymin: Minimum y-value of the original study extent
	extent.ymax: Maximum y-value of the original study extent
	
4. Missing data codes: 
	NA


DATA-SPECIFIC INFORMATION FOR: advanced/range_data_default.nc & advanced/range_data_raw.nc

1. Number of variables: 5

2. Number of cases/rows: 47675

3. Variable List: 
	Model 1: spatial prediction based on Maxent model trained using raw occurence points
	Model 2: spatial prediction based on Maxent model trained using presence cells
	Model 3: spatial prediction based on Maxent model trained using thinned presence cells
	Presence cells: number of occurrence records per cell
	Native regions: rasterized native WGSRPD-regions  

4. Missing data codes: 
	-999


DATA-SPECIFIC INFORMATION FOR: advanced/metadata_default.csv & advanced/metadata_raw.csv

1. Number of variables: 49

2. Number of cases/rows: 102091

3. Variable List: 
	speciesID: Unique identifiers for each species to link metadata and spatial data of the nc-files
	scientificname: Species name
	redlistcategory: IUCN threat level
	rank: Taxonomic rank
	family: Taxonomic family
	order: Taxonomic order
	class: Taxonomic class
	subdivision: Taxonomic subdivision
	division: Taxonomic division
	data: type of provided data at best level of detail one of Native region, Occurrence records or Maxent prediction
	moransI: Moran's Index based on the raw occurrence data
	raw.points: Number of raw occurrence points for the given species
	n.points: Number of occurrence points used for training the given model
	datatype: Data used for training the model, i.e. raw occurrence data, presence cells or thinned presence cells
	model: Model 1, Model 2 or Model 3
	settings: Best performing settings for the given model. Feature transformations out of linear, quadratic, hinge, product and threshold. Regularization multipliers out of 1,2,3,5 and 10.
	features: Selected feature transformations out of linear, quadratic, hinge, product and threshold
	rm: Selected regularization multiplier
	train.AUC: obtained AUC during model calibration
	avg.test.AUC: Average test AUC during model calibration
	var.test.AUC: Variance in testing AUC during model calibration
	avg.diff.AUC: Average difference in testing AUC during model calibration
	var.diff.AUC: Variance in testing AUC during model calibration
	avg.test.orMTP: Average proportion of testing localities with Maxent output values lower than the value associated with the training locality with the lowest value
	var.test.orMTP: Variance in proportion of testing localities with Maxent output values lower than the value associated with the training locality with the lowest value
	avg.test.or10pct: Average proportion of testing localities with Maxent output values lower than the value associated with the value that excludes the 10 percent of training localities with the lowest predicted suitability
	var.test.or10pct: Variance in proportion of testing localities with Maxent output values lower than the value associated with the value that excludes the 10 percent of training localities with the lowest predicted suitability
	cell.AUC: AUC values based on comparison to presence cells only
	cell.AUCPR: AUCPR values based on comparison to presence cells only
	cell.maxF1: Maximum F1-score based on comparison to presence cells only
	ref.AUC: AUC values based on comparison to expert-based reference range map
	ref.AUCPR: AUCPR values based on comparison to expert-based reference range map
	ref.maxF1: Maximum F1-score based on comparison to expert-based reference range map
	AICc: Corrected Akaike Information Criterion
	delta.AICc: Difference to best AICc in the same run
	parameters: Number of parameters considered in the given model
	n.variables: Number of variables considered in the given model
	variables: Variables considered in the given model
	cutoff.kappa: Threshold for converting Maxent range estimates into binary range map: Threshold that maximizes kappa
	cutoff.spec.sens: Threshold for converting Maxent range estimates into binary range map: Threshold at which sum of specificity and sensitivity is highest
	cutoff.no.omission: Threshold for converting Maxent range estimates into binary range map: Threshold allowing no omission of occurrence data
	cutoff.prevalence: Threshold for converting Maxent range estimates into binary range map: Threshold where observed and modeled prevalence are closest
	cutoff.equal.sens.spec: Threshold for converting Maxent range estimates into binary range map: Threshold where sensitivity and specificity are equal
	cutoff.sensitivity: Threshold for converting Maxent range estimates into binary range map: Threshold that maximizes sensitivity
	extent.xmin: Minimum x-value of the original study extent
	extent.xmax: Maximum x-value of the original study extent
	extent.ymin: Minimum y-value of the original study extent
	extent.ymax: Maximum y-value of the original study extent
	
4. Missing data codes: 
	NA

