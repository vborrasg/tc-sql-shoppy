CREATE OR REPLACE TABLE shoppy.categorias (
  codigo_categoria INT64 NOT NULL,
  nombre_categoria STRING NOT NULL,
  PRIMARY KEY (codigo_categoria) NOT ENFORCED
);



CREATE OR REPLACE TABLE shoppy.piezas (
  codigo_pieza   INT64  NOT NULL,
  nombre_pieza     STRING NOT NULL,
  color     STRING NOT NULL,
  precio_actual NUMERIC   NOT NULL,
  codigo_categoria_pieza INT64 NOT NULL,
  PRIMARY KEY (codigo_pieza) NOT ENFORCED,
  FOREIGN KEY (codigo_categoria_pieza) REFERENCES shoppy.categorias (codigo_categoria) NOT ENFORCED
);


CREATE OR REPLACE TABLE shoppy.proveedores (
  codigo_proveedor INT64   NOT NULL,
  nombre_proveedor   STRING  NOT NULL,
  direccion   STRING  NOT NULL,
  ciudad STRING NOT NULL,
  provincia   STRING NOT NULL,
  PRIMARY KEY (codigo_proveedor) NOT ENFORCED
);


CREATE OR REPLACE TABLE shoppy.suministros (
  codigo_suministros    INT64 NOT NULL,
  codigo_proveedor_sum       INT64 NOT NULL,
  codigo_pieza_sum      INT64 NOT NULL,
  cantidad           INT64 NOT NULL,
  importe           NUMERIC NOT NULL,
  fecha_entrega           DATE NOT NULL,
  PRIMARY KEY (codigo_suministros) NOT ENFORCED,
  FOREIGN KEY (codigo_proveedor_sum) REFERENCES shoppy.proveedores (codigo_proveedor) NOT ENFORCED,
  FOREIGN KEY (codigo_pieza_sum) REFERENCES shoppy.piezas (codigo_pieza) NOT ENFORCED
);
