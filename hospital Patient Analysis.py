# Import Libraries and load the dataset 
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns

df = pd.read_csv("healthcare_dataset.csv")
print(df.head())
print(df.shape)
print(df.info())

# checking missing values and duplicates
print("Missing values:")
print(df.isnull().sum())

print("\nDuplicate rows:")
print(df.duplicated().sum())

#  Clean the data

# Remove leading and trailing spaces from text columns
text_columns = df.select_dtypes(include="object").columns

for column in text_columns:
    df[column] = df[column].str.strip()

# Standardize patient-name capitalization
df["Name"] = df["Name"].str.title()

# Remove exact duplicate rows
df = df.drop_duplicates().copy()

# Convert dates
df["Date of Admission"] = pd.to_datetime(
    df["Date of Admission"],
    errors="coerce"
)

df["Discharge Date"] = pd.to_datetime(
    df["Discharge Date"],
    errors="coerce"
)

# Create length-of-stay column
df["Length of Stay"] = (
    df["Discharge Date"] - df["Date of Admission"]
).dt.days

# Mark billing records as valid or negative
df["Billing Status"] = np.where(
    df["Billing Amount"] >= 0,
    "Valid",
    "Negative/Adjustment"
)

print(df.shape)
print(df.head())

# Create age groups
age_bins = [0, 17, 30, 45, 60, float("inf")]
age_labels = [
    "Under 18",
    "18-30",
    "31-45",
    "46-60",
    "60+"
]

df["Age Group"] = pd.cut(
    df["Age"],
    bins=age_bins,
    labels=age_labels
)

# Create date columns
df["Admission Year"] = df["Date of Admission"].dt.year
df["Admission Month"] = df["Date of Admission"].dt.month_name()
df["Admission Month Number"] = df["Date of Admission"].dt.month
df["Admission Year-Month"] = (
    df["Date of Admission"].dt.to_period("M").astype(str)
)

# Calculate KPIs
valid_billing = df[df["Billing Amount"] >= 0]

total_admissions = len(df)
average_age = df["Age"].mean()
total_billing = valid_billing["Billing Amount"].sum()
average_billing = valid_billing["Billing Amount"].mean()
average_stay = df["Length of Stay"].mean()

emergency_admissions = (
    df["Admission Type"].eq("Emergency").sum()
)

abnormal_tests = (
    df["Test Results"].eq("Abnormal").sum()
)

emergency_rate = emergency_admissions / total_admissions * 100
abnormal_rate = abnormal_tests / total_admissions * 100

print(f"Total Admissions: {total_admissions:,}")
print(f"Average Age: {average_age:.2f}")
print(f"Total Valid Billing: ${total_billing:,.2f}")
print(f"Average Billing: ${average_billing:,.2f}")
print(f"Average Length of Stay: {average_stay:.2f} days")
print(f"Emergency Admission Rate: {emergency_rate:.2f}%")
print(f"Abnormal Test Rate: {abnormal_rate:.2f}%")

# Medical-condition chart
condition_counts = (
    df["Medical Condition"]
    .value_counts()
    .sort_values(ascending=True)
)

plt.figure(figsize=(10, 6))
condition_counts.plot(kind="barh")
plt.title("Admissions by Medical Condition")
plt.xlabel("Number of Admissions")
plt.ylabel("Medical Condition")
plt.tight_layout()
plt.show()

# Admission-type chart 
admission_counts = df["Admission Type"].value_counts()

plt.figure(figsize=(7, 5))
admission_counts.plot(kind="bar")
plt.title("Admissions by Admission Type")
plt.xlabel("Admission Type")
plt.ylabel("Number of Admissions")
plt.xticks(rotation=0)
plt.tight_layout()
plt.show()

# Gender distribution
gender_counts = df["Gender"].value_counts()

plt.figure(figsize=(6, 6))
gender_counts.plot(
    kind="pie",
    autopct="%1.1f%%",
    startangle=90
)
plt.title("Admissions by Gender")
plt.ylabel("")
plt.tight_layout()
plt.show()

# Monthly admission trend 
monthly_admissions = (
    df.groupby("Admission Year-Month")
      .size()
      .reset_index(name="Total Admissions")
)

monthly_admissions["Admission Year-Month"] = pd.to_datetime(
    monthly_admissions["Admission Year-Month"]
)

monthly_admissions = monthly_admissions.sort_values(
    "Admission Year-Month"
)

plt.figure(figsize=(14, 6))
plt.plot(
    monthly_admissions["Admission Year-Month"],
    monthly_admissions["Total Admissions"],
    marker="o",
    markersize=3
)
plt.title("Monthly Hospital Admission Trend")
plt.xlabel("Month")
plt.ylabel("Total Admissions")
plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# Average billing by medical condition 
billing_by_condition = (
    valid_billing.groupby("Medical Condition")["Billing Amount"]
    .mean()
    .sort_values(ascending=False)
)

plt.figure(figsize=(10, 6))
billing_by_condition.plot(kind="bar")
plt.title("Average Billing by Medical Condition")
plt.xlabel("Medical Condition")
plt.ylabel("Average Billing Amount")
plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# Test results by condition
test_condition = pd.crosstab(
    df["Medical Condition"],
    df["Test Results"]
)

test_condition.plot(
    kind="bar",
    stacked=True,
    figsize=(11, 6)
)

plt.title("Test Results by Medical Condition")
plt.xlabel("Medical Condition")
plt.ylabel("Number of Admissions")
plt.xticks(rotation=45)
plt.legend(title="Test Result")
plt.tight_layout()
plt.show()

# Average length of stay by condition 
stay_by_condition = (
    df.groupby("Medical Condition")["Length of Stay"]
    .mean()
    .sort_values(ascending=False)
)

plt.figure(figsize=(10, 6))
stay_by_condition.plot(kind="bar")
plt.title("Average Length of Stay by Medical Condition")
plt.xlabel("Medical Condition")
plt.ylabel("Average Days")
plt.xticks(rotation=45)
plt.tight_layout()
plt.show()

# Export cleaned data 
df.to_csv(
    "hospital_patient_cleaned.csv",
    index=False
)

print("Cleaned dataset exported successfully.")