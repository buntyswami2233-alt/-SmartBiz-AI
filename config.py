import os
from dotenv import load_dotenv

load_dotenv()

# Resolve the project root so relative SQLite paths always work
_BASE_DIR = os.path.dirname(os.path.abspath(__file__))


class Config:
    SECRET_KEY = os.getenv("SECRET_KEY", "dev-secret-key")
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    LOW_STOCK_THRESHOLD = int(os.getenv("LOW_STOCK_THRESHOLD", 10))
    REORDER_LEAD_DAYS = int(os.getenv("REORDER_LEAD_DAYS", 7))

    @staticmethod
    def _build_uri():
        db_type = os.getenv("DB_TYPE", "sqlite").lower()
        if db_type == "mysql":
            from urllib.parse import quote_plus
            host = os.getenv("DB_HOST", "localhost")
            port = os.getenv("DB_PORT", "3306")
            user = os.getenv("DB_USER", "root")
            password = quote_plus(os.getenv("DB_PASSWORD", ""))
            name = os.getenv("DB_NAME", "smart_business_ai")
            return f"mysql+pymysql://{user}:{password}@{host}:{port}/{name}"
        # Default: SQLite stored in project root
        db_path = os.path.join(_BASE_DIR, os.getenv("SQLITE_FILE", "smart_business.db"))
        return f"sqlite:///{db_path}"

    SQLALCHEMY_DATABASE_URI = _build_uri.__func__()


class DevelopmentConfig(Config):
    DEBUG = True


class ProductionConfig(Config):
    DEBUG = False


config = {
    "development": DevelopmentConfig,
    "production": ProductionConfig,
    "default": DevelopmentConfig,
}
