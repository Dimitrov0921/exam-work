from pydantic import BaseModel, ConfigDict 
from datetime import date

class EmployeeResponse(BaseModel):
    id: int
    first_name: str
    last_name: str
    department: str
    position: str
    salary: float
    hire_date: date
    is_active: bool

    model_config = ConfigDict(from_attributes=True)
    