import streamlit as st
import pandas as pd
from datetime import datetime
import json
import os

# File to store expenses
DATA_FILE = "expenses.json"

def load_expenses():
    if os.path.exists(DATA_FILE):
        with open(DATA_FILE, 'r') as f:
            return json.load(f)
    return []

def save_expenses(expenses):
    with open(DATA_FILE, 'w') as f:
        json.dump(expenses, f)

st.set_page_config(page_title="Expense Manager", page_icon="💰")
st.title("💰 Expense Manager")

# Initialize session state
if 'expenses' not in st.session_state:
    st.session_state.expenses = load_expenses()

# Add expense form
st.header("Add New Expense")
col1, col2, col3 = st.columns(3)

with col1:
    amount = st.number_input("Amount ($)", min_value=0.01, step=0.01)
with col2:
    category = st.selectbox("Category", ["Food", "Transport", "Shopping", "Bills", "Entertainment", "Other"])
with col3:
    date = st.date_input("Date", datetime.now())

description = st.text_input("Description")

if st.button("Add Expense"):
    expense = {
        "amount": amount,
        "category": category,
        "date": str(date),
        "description": description
    }
    st.session_state.expenses.append(expense)
    save_expenses(st.session_state.expenses)
    st.success("Expense added!")
    st.rerun()

# Display expenses
st.header("Expense Summary")

if st.session_state.expenses:
    df = pd.DataFrame(st.session_state.expenses)
    
    # Summary metrics
    col1, col2, col3 = st.columns(3)
    with col1:
        st.metric("Total Expenses", f"${df['amount'].sum():.2f}")
    with col2:
        st.metric("Number of Expenses", len(df))
    with col3:
        st.metric("Average Expense", f"${df['amount'].mean():.2f}")
    
    # Category breakdown
    st.subheader("By Category")
    category_summary = df.groupby('category')['amount'].sum().sort_values(ascending=False)
    st.bar_chart(category_summary)
    
    # Expense list
    st.subheader("All Expenses")
    st.dataframe(df[['date', 'category', 'amount', 'description']].sort_values('date', ascending=False))
    
    # Clear all button
    if st.button("Clear All Expenses", type="secondary"):
        st.session_state.expenses = []
        save_expenses([])
        st.rerun()
else:
    st.info("No expenses recorded yet. Add your first expense above!")
