library(dplyr)
library(readxl)
library(writexl)
library(dplyr)


## Definitions ##
#################

# Opens the sample
gallup_sample <- read_excel("Copy of Gallup Customer List 09.30.22.xlsx")

# Opens the reference doc for forestry
forestry_reference <- read_excel("Forestry Reference.xlsx")

# Creates comparison vector out of gallup id
gallup_ID_vector <- gallup_sample$`Merged Named Party OID`



## Data Frames##
################

# Creates working sample of 
remove_duplicates <- gallup_sample

# Flags Duplicated ID's
remove_duplicates$Duplicated <- duplicated(remove_duplicates$`Merged Named Party OID`)

# Filters out duplicated ID's
remove_duplicates <- dplyr::filter(remove_duplicates, Duplicated == FALSE)

# Removes Duplicated column from data frame
remove_duplicates$Duplicated = NULL

# Binds the two data frames
rbinded_dataframe <- rbind(remove_duplicates, forestry_reference)

# Filters the data of any members of forestry_reference with ID's that arent in the gallup_id_vesctor
rbinded_df_clean <- dplyr::filter(rbinded_dataframe, rbinded_dataframe$`Merged Named Party OID` %in% gallup_ID_vector)

# Adds duplicate column and flags duplicate items
rbinded_df_clean$Duplicated = duplicated(rbinded_df_clean$`Merged Named Party OID`)



## Verify process ##
###################

# Testing Data Frame to ensure the program is matching correctly
testing <- dplyr::filter(forestry_reference, forestry_reference$`Merged Named Party OID` %in% remove_duplicates$`Merged Named Party OID`)

# Tests that the number of rows in the sample we used and
# the number of rows we started with are the same
temp <- dplyr::filter(gallup_sample, gallup_sample$`Merged Named Party OID` %in% rbinded_df_clean$`Merged Named Party OID`)
same_rows <- nrow(temp) == nrow(gallup_sample)

# Confirms that added rows and number of flagged duplicates match
rows_and_duplicates_match <- nrow(dplyr::filter(rbinded_df_clean, Duplicated == TRUE)) == (nrow(rbinded_df_clean) - nrow(remove_duplicates))


# Writes the excel file
if (rows_and_duplicates_match == TRUE & same_rows == TRUE) {
  write_xlsx(rbinded_df_clean, "Gallup Customer List Catchall with Forestry 09.30.22.xlsx")
  } else {
  print("Errors detected. Check data.")
}









# Formula for the duplicate row. =IF(COUNTIF(A:A,A2)-1 >0, "Y", "")