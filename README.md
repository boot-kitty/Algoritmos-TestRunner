# Algoritmos-TestRunner

### DISCLAIMER: este no es un script oficial del ramo. Y no me responsabilizo por ningún tipo de daño o pérdida en la que se pueda incurrir mediante su uso.

## 1. Setup

### 1.1 Directorio del script 
Primero descarga el script con su archivo de configuración, y ubica ambos donde se encuentra el ```root``` de tu repositorio. En mi caso el directorio se ve de la siguiente forma:

```
/
|- Tests
|    |-- P1
|    |-- P2
|- t1p1.py
|- t1p2.py
|- run-tests.sh
|- test_runner.config
```

### 1.2 Archivos necesarios  
- Asegurate que la carpeta con los tests se encuentra en este mismo repositorio, o bien especifica su path en `test_runner.config`

### 1.3 Permisos de ejecución
Luego para darle permiso de ejecución al script corre el siguiente comando:
```bash
chmod +x run-tests.sh
```

## 2. How to run

### 2.1 Run tests
Para correr los tests utiliza el siguiente comando
```bash
./run-tests.sh
```

## 3. Extendiendo los tests

Para agregar mas tests asegurate de tener un par de archivos `ìnput_xx` `output_xx.txt` con los inputs del programa y output esperado
