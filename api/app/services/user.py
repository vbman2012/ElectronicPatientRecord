from sqlalchemy.orm import Session
from typing import List, Optional, Any
from app.models.user import User
from app.schemas.user import UserCreate, UserUpdate
from app.repositories.user import user_repository
from app.core.exceptions import BadRequestException, NotFoundException
from app.core.security import hash_password, verify_password

class UserService:
    def create_user(self, db: Session, *, obj_in: UserCreate, actor_id: Any = None) -> User:
        user = user_repository.get_by_email(db, email=obj_in.email)
        if user:
            raise BadRequestException("A user with this email already exists")
        new_user = user_repository.create(db, obj_in=obj_in)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="CREATE",
            entity_type="user",
            entity_id=new_user.id,
            description=f"Created user {new_user.email} with role {new_user.role}"
        )
        return new_user

    def update_user(self, db: Session, *, user_id: Any, obj_in: UserUpdate, actor_id: Any = None) -> User:
        user = user_repository.get(db, id=user_id)
        if not user:
            raise NotFoundException("User not found")
            
        update_data = obj_in.model_dump(exclude_unset=True)
        if "password" in update_data and update_data["password"]:
            update_data["hashed_password"] = hash_password(update_data["password"])
            del update_data["password"]
            
        if "email" in update_data and update_data["email"] != user.email:
            existing = user_repository.get_by_email(db, email=update_data["email"])
            if existing:
                raise BadRequestException("A user with this email already exists")
                
        updated_user = user_repository.update(db, db_obj=user, obj_in=update_data)
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=actor_id,
            action="UPDATE",
            entity_type="user",
            entity_id=updated_user.id,
            description=f"Updated user {updated_user.email} fields: {', '.join(update_data.keys())}"
        )
        return updated_user

    def reset_password(self, db: Session, *, user: User, old_password: str, new_password: str) -> User:
        if not verify_password(old_password, user.hashed_password):
            raise BadRequestException("Incorrect old password")
        updated_user = user_repository.update(db, db_obj=user, obj_in={"hashed_password": hash_password(new_password)})
        
        from app.services.audit import audit_service
        audit_service.log_action(
            db,
            user_id=user.id,
            action="UPDATE",
            entity_type="user",
            entity_id=user.id,
            description=f"User {user.email} reset password"
        )
        return updated_user

user_service = UserService()
