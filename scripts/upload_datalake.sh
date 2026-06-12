#!/bin/bash

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}=====================================${NC}"
echo -e "${YELLOW}   CONFIGURANDO DATA LAKE EN HDFS${NC}"
echo -e "${YELLOW}=====================================${NC}"

# Crear directorio local
mkdir -p ./data/raw

# 1. Crear archivo pequeño CSV
echo -e "${GREEN}📝 Creando archivo ventas_2024.csv...${NC}"
cat > ./data/raw/ventas_2024.csv << 'EOF'
id,fecha,producto,categoria,monto,region,vendedor_id
1,2024-01-15,Laptop,Electronica,1200.00,Norte,V001
2,2024-01-16,Mouse,Electronica,25.50,Sur,V002
3,2024-01-17,Teclado,Electronica,45.00,Centro,V001
4,2024-01-18,Monitor,Electronica,350.00,Norte,V003
5,2024-01-19,Webcam,Electronica,89.99,Sur,V002
6,2024-01-20,Laptop,Electronica,1150.00,Centro,V001
7,2024-01-21,Mouse,Electronica,25.50,Norte,V004
8,2024-01-22,Disco Duro,Electronica,85.00,Sur,V002
9,2024-01-23,Impresora,Electronica,220.00,Centro,V003
10,2024-01-24,Laptop,Electronica,1300.00,Norte,V001
EOF

# 2. Crear archivo grande CSV (100 registros para no alargar)
echo -e "${GREEN}📝 Creando archivo ventas_grande.csv (100 registros)...${NC}"
echo "id,fecha,producto,categoria,monto,region,vendedor_id" > ./data/raw/ventas_grande.csv
for i in {1..100}; do
  dia=$((RANDOM % 28 + 1))
  producto=$((RANDOM % 20))
  categoria=$((RANDOM % 5))
  monto=$((RANDOM % 1000 + 1))
  region=$((RANDOM % 4))
  vendedor=$((RANDOM % 50))
  echo "$i,2024-01-$(printf "%02d" $dia),Producto$producto,Categoria$categoria,$monto,Region$region,V$(printf "%03d" $vendedor)"
done >> ./data/raw/ventas_grande.csv

# 3. Crear archivo JSON
echo -e "${GREEN}📝 Creando archivo ventas_2024.json...${NC}"
cat > ./data/raw/ventas_2024.json << 'EOF'
{"id":1,"fecha":"2024-01-15","producto":"Laptop","categoria":"Electronica","monto":1200,"region":"Norte","vendedor_id":"V001"}
{"id":2,"fecha":"2024-01-16","producto":"Mouse","categoria":"Electronica","monto":25.50,"region":"Sur","vendedor_id":"V002"}
{"id":3,"fecha":"2024-01-17","producto":"Teclado","categoria":"Electronica","monto":45,"region":"Centro","vendedor_id":"V001"}
{"id":4,"fecha":"2024-01-18","producto":"Monitor","categoria":"Electronica","monto":350,"region":"Norte","vendedor_id":"V003"}
{"id":5,"fecha":"2024-01-19","producto":"Webcam","categoria":"Electronica","monto":89.99,"region":"Sur","vendedor_id":"V002"}
EOF

# 4. Crear directorios en HDFS
echo -e "${GREEN}📁 Creando directorios en HDFS...${NC}"
docker exec hadoop-namenode hdfs dfs -mkdir -p /user/hue/datalake/{csv,json,parquet,logs}

# 5. Copiar y subir archivos
echo -e "${GREEN}⬆️ Subiendo archivos a HDFS...${NC}"
docker cp ./data/raw/ventas_2024.csv hadoop-namenode:/tmp/
docker cp ./data/raw/ventas_grande.csv hadoop-namenode:/tmp/
docker cp ./data/raw/ventas_2024.json hadoop-namenode:/tmp/

docker exec hadoop-namenode hdfs dfs -put -f /tmp/ventas_2024.csv /user/hue/datalake/csv/
docker exec hadoop-namenode hdfs dfs -put -f /tmp/ventas_grande.csv /user/hue/datalake/csv/
docker exec hadoop-namenode hdfs dfs -put -f /tmp/ventas_2024.json /user/hue/datalake/json/

# 6. Mostrar resultados
echo -e "\n${GREEN}✅ DATA LAKE CONFIGURADO!${NC}"
echo -e "\n${YELLOW}📊 Resumen de archivos en HDFS:${NC}"
docker exec hadoop-namenode hdfs dfs -ls -R /user/hue/datalake/ | grep -E "csv|json"

echo -e "\n${YELLOW}🔍 Verificando contenido:${NC}"
echo "CSV pequeño: \$(docker exec hadoop-namenode hdfs dfs -cat /user/hue/datalake/csv/ventas_2024.csv | wc -l) líneas"
echo "CSV grande: \$(docker exec hadoop-namenode hdfs dfs -cat /user/hue/datalake/csv/ventas_grande.csv | wc -l) líneas"
echo "JSON: \$(docker exec hadoop-namenode hdfs dfs -cat /user/hue/datalake/json/ventas_2024.json | wc -l) líneas"
