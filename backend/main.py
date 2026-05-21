from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import text
from database import get_db
from schema import EmployeeResponse

app = FastAPI(title="Employee API Engine")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get('/employees', response_model=list[EmployeeResponse])
async def get_employees(db: AsyncSession = Depends(get_db)):
    query = text("SELECT id, first_name, last_name, department, position, salary, hire_date, is_active FROM employees")
    result = await db.execute(query)
    
    # Safely converts SQL rows to key-value pairs matching our schema fields
    return result.mappings().all()

@app.get('/employees/{employee_id}', response_model=EmployeeResponse)
async def get_employee(employee_id: int, db: AsyncSession = Depends(get_db)):
    query = text("SELECT id, first_name, last_name, department, position, salary, hire_date, is_active FROM employees WHERE id = :id")
    result = await db.execute(query, {"id": employee_id})
    employee = result.mappings().fetchone()
    
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Employee with ID {employee_id} not found."
        )
        
    return employee


