import os
from hashlib import sha3_256


def calculate_variant() -> int:
    """Вычислить номер варианта на основе учебной группы и ФИО."""
    study_group = os.getenv("STUDY_GROUP", "211-331")
    fullname = os.getenv("FULLNAME", "Иванов Иван Иванович")
    suffix = "Высоконагруженные системы. Лабораторная работа 4"

    msg = f"{study_group} {fullname} {suffix}"
    var_total = 10
    return int(sha3_256(msg.encode("utf-8")).hexdigest(), 16) % var_total + 1


variant = calculate_variant()
print(f"Вариант лабораторной работы: {variant}")


if __name__ == "__main__":
    print(f"Запуск системы обработки данных IoT (Вариант {variant})")
    print("=" * 50)