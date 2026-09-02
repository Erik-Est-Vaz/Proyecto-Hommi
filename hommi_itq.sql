--
-- PostgreSQL database dump
--

\restrict MTJmGwwTFWQTdhfH09fvhsWEZQaYeFRsmf4DjKIDwKr7IkLvaKBpmAFUNHSHrA7

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

-- Started on 2026-09-02 17:00:02

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 20844)
-- Name: unaccent; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS unaccent WITH SCHEMA public;


--
-- TOC entry 4549 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION unaccent; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION unaccent IS 'text search dictionary that removes accents';


--
-- TOC entry 261 (class 1255 OID 21368)
-- Name: fn_auditoria_alojamiento(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_auditoria_alojamiento() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO alojamiento_bitacora (id_old, accion)
        VALUES (NEW.id_alojamiento, 'A');
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO alojamiento_bitacora (id_old, dir_old, precio_old, accion)
        VALUES (OLD.id_alojamiento, OLD.direccion, OLD.precio_mensual, 'C');
    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO alojamiento_bitacora (id_old, dir_old, precio_old, accion)
        VALUES (OLD.id_alojamiento, OLD.direccion, OLD.precio_mensual, 'B');
    END IF;
    RETURN (CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END);
END;
$$;


ALTER FUNCTION public.fn_auditoria_alojamiento() OWNER TO postgres;

--
-- TOC entry 262 (class 1255 OID 21381)
-- Name: fn_auditoria_alojamiento_imagen(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.fn_auditoria_alojamiento_imagen() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO alojamiento_imagen_bitacora (id_old, aloj_old, url_old, principal_old, accion)
        VALUES (NEW.id_imagen, NEW.alojamiento_id, NEW.url, NEW.es_principal, 'A');
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO alojamiento_imagen_bitacora (id_old, aloj_old, url_old, principal_old, accion)
        VALUES (OLD.id_imagen, OLD.alojamiento_id, OLD.url, OLD.es_principal, 'C');
    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO alojamiento_imagen_bitacora (id_old, aloj_old, url_old, principal_old, accion)
        VALUES (OLD.id_imagen, OLD.alojamiento_id, OLD.url, OLD.es_principal, 'B');
    END IF;
    RETURN (CASE WHEN TG_OP = 'DELETE' THEN OLD ELSE NEW END);
END;
$$;


ALTER FUNCTION public.fn_auditoria_alojamiento_imagen() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 230 (class 1259 OID 21219)
-- Name: administrador; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.administrador (
    id_usuario integer NOT NULL
);


ALTER TABLE public.administrador OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 21332)
-- Name: administrador_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.administrador_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.administrador_bitacora OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 21331)
-- Name: administrador_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.administrador_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.administrador_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4550 (class 0 OID 0)
-- Dependencies: 246
-- Name: administrador_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.administrador_bitacora_id_bit_seq OWNED BY public.administrador_bitacora.id_bit;


--
-- TOC entry 232 (class 1259 OID 21231)
-- Name: alojamiento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento (
    id_alojamiento integer NOT NULL,
    arrendador_id integer,
    disponibilidad_id integer,
    direccion character varying(200) NOT NULL,
    colonia character varying(70) NOT NULL,
    codigo_postal character(5) NOT NULL,
    precio_mensual numeric(10,2) NOT NULL,
    descripcion text
);


ALTER TABLE public.alojamiento OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 21342)
-- Name: alojamiento_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    dir_old text,
    precio_old numeric(10,2),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.alojamiento_bitacora OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 21341)
-- Name: alojamiento_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.alojamiento_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alojamiento_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4551 (class 0 OID 0)
-- Dependencies: 248
-- Name: alojamiento_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.alojamiento_bitacora_id_bit_seq OWNED BY public.alojamiento_bitacora.id_bit;


--
-- TOC entry 231 (class 1259 OID 21230)
-- Name: alojamiento_id_alojamiento_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.alojamiento_id_alojamiento_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alojamiento_id_alojamiento_seq OWNER TO postgres;

--
-- TOC entry 4552 (class 0 OID 0)
-- Dependencies: 231
-- Name: alojamiento_id_alojamiento_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.alojamiento_id_alojamiento_seq OWNED BY public.alojamiento.id_alojamiento;


--
-- TOC entry 256 (class 1259 OID 21383)
-- Name: alojamiento_imagen; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento_imagen (
    id_imagen integer NOT NULL,
    alojamiento_id integer NOT NULL,
    url character varying(255) NOT NULL,
    es_principal boolean DEFAULT false NOT NULL,
    orden smallint DEFAULT 0 NOT NULL,
    descripcion character varying(150),
    fecha_alta timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.alojamiento_imagen OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 21372)
-- Name: alojamiento_imagen_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento_imagen_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    aloj_old integer,
    url_old character varying(255),
    principal_old boolean,
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.alojamiento_imagen_bitacora OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 21371)
-- Name: alojamiento_imagen_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.alojamiento_imagen_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alojamiento_imagen_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4553 (class 0 OID 0)
-- Dependencies: 253
-- Name: alojamiento_imagen_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.alojamiento_imagen_bitacora_id_bit_seq OWNED BY public.alojamiento_imagen_bitacora.id_bit;


--
-- TOC entry 255 (class 1259 OID 21382)
-- Name: alojamiento_imagen_id_imagen_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.alojamiento_imagen_id_imagen_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alojamiento_imagen_id_imagen_seq OWNER TO postgres;

--
-- TOC entry 4554 (class 0 OID 0)
-- Dependencies: 255
-- Name: alojamiento_imagen_id_imagen_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.alojamiento_imagen_id_imagen_seq OWNED BY public.alojamiento_imagen.id_imagen;


--
-- TOC entry 233 (class 1259 OID 21254)
-- Name: alojamiento_servicio; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento_servicio (
    alojamiento_id integer NOT NULL,
    servicio_id integer NOT NULL
);


ALTER TABLE public.alojamiento_servicio OWNER TO postgres;

--
-- TOC entry 251 (class 1259 OID 21354)
-- Name: alojamiento_servicio_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alojamiento_servicio_bitacora (
    id_bit integer NOT NULL,
    id_aloj_old integer,
    id_serv_old integer,
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.alojamiento_servicio_bitacora OWNER TO postgres;

--
-- TOC entry 250 (class 1259 OID 21353)
-- Name: alojamiento_servicio_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.alojamiento_servicio_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.alojamiento_servicio_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4555 (class 0 OID 0)
-- Dependencies: 250
-- Name: alojamiento_servicio_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.alojamiento_servicio_bitacora_id_bit_seq OWNED BY public.alojamiento_servicio_bitacora.id_bit;


--
-- TOC entry 229 (class 1259 OID 21206)
-- Name: arrendador; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.arrendador (
    id_usuario integer NOT NULL,
    telefono character varying(15) NOT NULL,
    estado_verificacion boolean DEFAULT false
);


ALTER TABLE public.arrendador OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 21322)
-- Name: arrendador_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.arrendador_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    tel_old character varying(15),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.arrendador_bitacora OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 21321)
-- Name: arrendador_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.arrendador_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.arrendador_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4556 (class 0 OID 0)
-- Dependencies: 244
-- Name: arrendador_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.arrendador_bitacora_id_bit_seq OWNED BY public.arrendador_bitacora.id_bit;


--
-- TOC entry 223 (class 1259 OID 21157)
-- Name: cat_disponibilidad; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cat_disponibilidad (
    id_catdispon integer NOT NULL,
    disponibilidad character varying(30) NOT NULL
);


ALTER TABLE public.cat_disponibilidad OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 21282)
-- Name: cat_disponibilidad_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cat_disponibilidad_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    val_old character varying(30),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.cat_disponibilidad_bitacora OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 21281)
-- Name: cat_disponibilidad_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cat_disponibilidad_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cat_disponibilidad_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4557 (class 0 OID 0)
-- Dependencies: 236
-- Name: cat_disponibilidad_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cat_disponibilidad_bitacora_id_bit_seq OWNED BY public.cat_disponibilidad_bitacora.id_bit;


--
-- TOC entry 222 (class 1259 OID 21156)
-- Name: cat_disponibilidad_id_catdispon_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cat_disponibilidad_id_catdispon_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cat_disponibilidad_id_catdispon_seq OWNER TO postgres;

--
-- TOC entry 4558 (class 0 OID 0)
-- Dependencies: 222
-- Name: cat_disponibilidad_id_catdispon_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cat_disponibilidad_id_catdispon_seq OWNED BY public.cat_disponibilidad.id_catdispon;


--
-- TOC entry 221 (class 1259 OID 21148)
-- Name: cat_sexo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cat_sexo (
    id_catsexo integer NOT NULL,
    sexo character varying(10) NOT NULL
);


ALTER TABLE public.cat_sexo OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 21272)
-- Name: cat_sexo_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cat_sexo_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    val_old character varying(20),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.cat_sexo_bitacora OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 21271)
-- Name: cat_sexo_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cat_sexo_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cat_sexo_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4559 (class 0 OID 0)
-- Dependencies: 234
-- Name: cat_sexo_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cat_sexo_bitacora_id_bit_seq OWNED BY public.cat_sexo_bitacora.id_bit;


--
-- TOC entry 220 (class 1259 OID 21147)
-- Name: cat_sexo_id_catsexo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cat_sexo_id_catsexo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cat_sexo_id_catsexo_seq OWNER TO postgres;

--
-- TOC entry 4560 (class 0 OID 0)
-- Dependencies: 220
-- Name: cat_sexo_id_catsexo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cat_sexo_id_catsexo_seq OWNED BY public.cat_sexo.id_catsexo;


--
-- TOC entry 228 (class 1259 OID 21189)
-- Name: estudiante; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.estudiante (
    id_usuario integer NOT NULL,
    id_catsexo integer,
    universidad character varying(100) NOT NULL
);


ALTER TABLE public.estudiante OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 21312)
-- Name: estudiante_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.estudiante_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    univ_old character varying(100),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.estudiante_bitacora OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 21311)
-- Name: estudiante_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.estudiante_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.estudiante_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4561 (class 0 OID 0)
-- Dependencies: 242
-- Name: estudiante_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.estudiante_bitacora_id_bit_seq OWNED BY public.estudiante_bitacora.id_bit;


--
-- TOC entry 225 (class 1259 OID 21166)
-- Name: servicio; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.servicio (
    id_servicio integer NOT NULL,
    nombre character varying(50) NOT NULL,
    descripcion text
);


ALTER TABLE public.servicio OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 21292)
-- Name: servicio_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.servicio_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    val_old character varying(50),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.servicio_bitacora OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 21291)
-- Name: servicio_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.servicio_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.servicio_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4562 (class 0 OID 0)
-- Dependencies: 238
-- Name: servicio_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.servicio_bitacora_id_bit_seq OWNED BY public.servicio_bitacora.id_bit;


--
-- TOC entry 224 (class 1259 OID 21165)
-- Name: servicio_id_servicio_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.servicio_id_servicio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.servicio_id_servicio_seq OWNER TO postgres;

--
-- TOC entry 4563 (class 0 OID 0)
-- Dependencies: 224
-- Name: servicio_id_servicio_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.servicio_id_servicio_seq OWNED BY public.servicio.id_servicio;


--
-- TOC entry 227 (class 1259 OID 21177)
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario (
    id_usuario integer NOT NULL,
    nombre character varying(100) NOT NULL,
    correo character varying(100) NOT NULL,
    contrasena character varying(255) NOT NULL
);


ALTER TABLE public.usuario OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 21302)
-- Name: usuario_bitacora; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario_bitacora (
    id_bit integer NOT NULL,
    id_old integer,
    nombre_old character varying(100),
    correo_old character varying(100),
    accion character(1),
    usuario character varying(50) DEFAULT CURRENT_USER,
    fecha timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.usuario_bitacora OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 21301)
-- Name: usuario_bitacora_id_bit_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_bitacora_id_bit_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_bitacora_id_bit_seq OWNER TO postgres;

--
-- TOC entry 4564 (class 0 OID 0)
-- Dependencies: 240
-- Name: usuario_bitacora_id_bit_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_bitacora_id_bit_seq OWNED BY public.usuario_bitacora.id_bit;


--
-- TOC entry 226 (class 1259 OID 21176)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 4565 (class 0 OID 0)
-- Dependencies: 226
-- Name: usuario_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_id_usuario_seq OWNED BY public.usuario.id_usuario;


--
-- TOC entry 252 (class 1259 OID 21363)
-- Name: vista_alojamientos; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vista_alojamientos AS
 SELECT a.id_alojamiento,
    a.direccion,
    a.colonia,
    a.precio_mensual,
    cd.disponibilidad
   FROM (public.alojamiento a
     JOIN public.cat_disponibilidad cd ON ((a.disponibilidad_id = cd.id_catdispon)));


ALTER VIEW public.vista_alojamientos OWNER TO postgres;

--
-- TOC entry 4290 (class 2604 OID 21335)
-- Name: administrador_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.administrador_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.administrador_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4271 (class 2604 OID 21234)
-- Name: alojamiento id_alojamiento; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento ALTER COLUMN id_alojamiento SET DEFAULT nextval('public.alojamiento_id_alojamiento_seq'::regclass);


--
-- TOC entry 4293 (class 2604 OID 21345)
-- Name: alojamiento_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.alojamiento_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4302 (class 2604 OID 21386)
-- Name: alojamiento_imagen id_imagen; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_imagen ALTER COLUMN id_imagen SET DEFAULT nextval('public.alojamiento_imagen_id_imagen_seq'::regclass);


--
-- TOC entry 4299 (class 2604 OID 21375)
-- Name: alojamiento_imagen_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_imagen_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.alojamiento_imagen_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4296 (class 2604 OID 21357)
-- Name: alojamiento_servicio_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_servicio_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.alojamiento_servicio_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4287 (class 2604 OID 21325)
-- Name: arrendador_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.arrendador_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.arrendador_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4267 (class 2604 OID 21160)
-- Name: cat_disponibilidad id_catdispon; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_disponibilidad ALTER COLUMN id_catdispon SET DEFAULT nextval('public.cat_disponibilidad_id_catdispon_seq'::regclass);


--
-- TOC entry 4275 (class 2604 OID 21285)
-- Name: cat_disponibilidad_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_disponibilidad_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.cat_disponibilidad_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4266 (class 2604 OID 21151)
-- Name: cat_sexo id_catsexo; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_sexo ALTER COLUMN id_catsexo SET DEFAULT nextval('public.cat_sexo_id_catsexo_seq'::regclass);


--
-- TOC entry 4272 (class 2604 OID 21275)
-- Name: cat_sexo_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_sexo_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.cat_sexo_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4284 (class 2604 OID 21315)
-- Name: estudiante_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.estudiante_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4268 (class 2604 OID 21169)
-- Name: servicio id_servicio; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicio ALTER COLUMN id_servicio SET DEFAULT nextval('public.servicio_id_servicio_seq'::regclass);


--
-- TOC entry 4278 (class 2604 OID 21295)
-- Name: servicio_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicio_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.servicio_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4269 (class 2604 OID 21180)
-- Name: usuario id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuario_id_usuario_seq'::regclass);


--
-- TOC entry 4281 (class 2604 OID 21305)
-- Name: usuario_bitacora id_bit; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_bitacora ALTER COLUMN id_bit SET DEFAULT nextval('public.usuario_bitacora_id_bit_seq'::regclass);


--
-- TOC entry 4518 (class 0 OID 21219)
-- Dependencies: 230
-- Data for Name: administrador; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.administrador (id_usuario) FROM stdin;
3
\.


--
-- TOC entry 4535 (class 0 OID 21332)
-- Dependencies: 247
-- Data for Name: administrador_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.administrador_bitacora (id_bit, id_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4520 (class 0 OID 21231)
-- Dependencies: 232
-- Data for Name: alojamiento; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento (id_alojamiento, arrendador_id, disponibilidad_id, direccion, colonia, codigo_postal, precio_mensual, descripcion) FROM stdin;
7	2	3	Invierno 100	Col. lindavista	76164	5000.00	una casa muy  muy bonita
8	2	3	Av. Universidad 120, Col. Centro, Querétaro	Col. Centro	76000	3500.00	Habitación amueblada ideal para estudiantes. Cuenta con cama individual, escritorio y clóset grande. Ambiente tranquilo y seguro, a solo 5 minutos caminando de la facultad.
9	2	3	Calle Fuego 45, Col. Jardines de la Hacienda, Querétaro	Col. Jardines de la Hacienda	76180	15500.00	Departamento compartido con dos estudiantes más. Cocina equipada, área de lavado y sala común. El precio incluye la limpieza de áreas comunes una vez por semana.
10	2	3	Privada San Giorgio 210, Col. Juriquilla, Querétaro	Col. Juriquilla	76230	7000.00	Hermoso estudio independiente con baño propio y cocineta. Entrada totalmente autónoma. Perfecto para estudiantes de posgrado o que buscan total privacidad. No se aceptan mascotas.
11	2	3	Calle Corregidora 542, Col. Niños Héroes, Querétaro	Col. Niños Héroes	76010	3800.00	Habitación individual en casa de asistencia exclusiva para estudiantes mujeres. Cocina comunitaria equipada, área de comedor y reglamento interno de convivencia para garantizar el estudio. Excelente ubicación con transporte público a la mano.
12	2	3	Paseo de la República 10500, Col. El Salitre, Querétaro	Col. El Salitre	76127	6500.00	Habitación con baño privado dentro de un departamento en condominio privado. Seguridad 24/7, acceso a amenidades como alberca y gimnasio. Estacionamiento para un auto incluido. Busco roomie ordenado y limpio.
13	2	3	Calle San Rafael 12, Col. San Roque, Querétaro	Col. San Roque	76150	2800.00	Cuarto pequeño y económico ideal para estudiantes con presupuesto ajustado. Entrada independiente desde la calle, baño propio, espacio para una cama individual y una mesa pequeña. Zona muy comercial con tiendas y lavanderías cerca.
14	5	1	Gg	Gv	58852	5.00	Hhg
\.


--
-- TOC entry 4537 (class 0 OID 21342)
-- Dependencies: 249
-- Data for Name: alojamiento_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento_bitacora (id_bit, id_old, dir_old, precio_old, accion, usuario, fecha) FROM stdin;
3	4	\N	\N	A	postgres	2026-05-28 13:36:57.300008
4	5	\N	\N	A	postgres	2026-05-28 13:43:52.201578
5	4	Av. de la Tecnología #404	3500.00	B	postgres	2026-05-28 13:52:20.167819
6	6	\N	\N	A	postgres	2026-05-28 13:57:57.841161
7	5	Av. de la Tecnología #404	3500.00	C	postgres	2026-05-28 14:22:47.09822
8	5	Av. de la Tecnología #404, Interior B	3900.00	C	postgres	2026-05-28 14:23:28.660759
9	5	Av. de la Tecnología #404, Interior B	12000.00	C	postgres	2026-05-28 14:28:40.414681
10	5	Av. de la Tecnología #404, Interior B	4800.00	B	postgres	2026-05-28 15:04:19.539533
11	6	Av. de la Tecnología #404	3500.00	B	postgres	2026-05-28 15:04:26.101314
12	7	\N	\N	A	postgres	2026-05-28 17:33:27.030724
13	7	Invierno 100	5000.00	C	postgres	2026-05-28 17:38:35.213019
14	7	Invierno 100	5000.00	C	postgres	2026-05-28 17:40:02.045657
15	7	Invierno 100	5000.00	C	postgres	2026-05-28 19:48:04.836868
16	7	Invierno 100	5000.00	C	postgres	2026-05-28 19:59:09.306165
17	7	Invierno 100	5000.00	C	postgres	2026-05-28 20:00:08.008894
18	8	\N	\N	A	postgres	2026-05-28 20:16:03.916979
19	9	\N	\N	A	postgres	2026-05-28 20:19:21.313444
20	10	\N	\N	A	postgres	2026-05-28 20:25:57.543505
21	11	\N	\N	A	postgres	2026-05-28 20:30:43.88291
22	12	\N	\N	A	postgres	2026-05-28 20:34:47.906393
23	13	\N	\N	A	postgres	2026-05-28 20:40:23.172408
24	14	\N	\N	A	postgres	2026-05-29 04:54:55.844819
25	15	\N	\N	A	postgres	2026-06-01 07:10:57.323831
26	15	P. de México 	5000.00	B	postgres	2026-06-01 07:11:16.132054
\.


--
-- TOC entry 4543 (class 0 OID 21383)
-- Dependencies: 256
-- Data for Name: alojamiento_imagen; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento_imagen (id_imagen, alojamiento_id, url, es_principal, orden, descripcion, fecha_alta) FROM stdin;
34	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-705842532_27613067624951409_2393527837274538622_n.jpg	f	0	\N	2026-05-28 20:00:08.008894
35	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-706418720_27613067531618085_5013555152934984228_n.jpg	f	0	\N	2026-05-28 20:00:08.008894
36	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-707153929_27613067481618090_2941206108292505625_n.jpg	f	0	\N	2026-05-28 20:00:08.008894
37	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-707647269_27613067371618101_3913857952057831474_n.jpg	f	0	\N	2026-05-28 20:00:08.008894
38	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-704992628_27613106048280900_7781149382080271252_n.jpg	f	0	\N	2026-05-28 20:00:08.008894
39	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362468-648418965_2162145444559741_3547930168631342592_n.jpg	f	0	\N	2026-05-28 20:16:03.916979
40	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-631094380_2136934903747462_6718159790858064829_n.jpg	f	0	\N	2026-05-28 20:16:03.916979
41	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-630116384_2136934987080787_1118142482020009151_n.jpg	f	0	\N	2026-05-28 20:16:03.916979
42	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-631351413_2136934890414130_611376936825549861_n.jpg	f	0	\N	2026-05-28 20:16:03.916979
43	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-630174419_2136934907080795_4345605258790263222_n.jpg	f	0	\N	2026-05-28 20:16:03.916979
44	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-707506512_122121587955225668_7087787139929331373_n.jpg	f	0	\N	2026-05-28 20:19:21.313444
45	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-708230509_122121584841225668_5271096770750701602_n.jpg	f	0	\N	2026-05-28 20:19:21.313444
46	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-706474750_122121584817225668_7117737402716272745_n.jpg	f	0	\N	2026-05-28 20:19:21.313444
47	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-707965191_122121584823225668_6115388325469764297_n.jpg	f	0	\N	2026-05-28 20:19:21.313444
48	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708050067_27299042216357232_8693670525651239924_n.jpg	f	0	\N	2026-05-28 20:25:57.543505
49	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-707678765_27299129519681835_489519341503689465_n.jpg	f	0	\N	2026-05-28 20:25:57.543505
50	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708512865_27299042163023904_6851296875013535707_n.jpg	f	0	\N	2026-05-28 20:25:57.543505
51	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708089008_27299042176357236_1061619870135528081_n.jpg	f	0	\N	2026-05-28 20:25:57.543505
52	11	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000243317-702501947_122124658845193682_5501888236810589527_n.jpg	f	0	\N	2026-05-28 20:30:43.88291
53	11	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000243317-702652346_122124658785193682_7455427767829731317_n.jpg	f	0	\N	2026-05-28 20:30:43.88291
54	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-598759592_854837913930981_6464727413039016216_n.jpg	f	0	\N	2026-05-28 20:34:47.906393
55	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-597976265_1385321216299902_4387777901305033276_n.jpg	f	0	\N	2026-05-28 20:34:47.906393
56	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-706971782_767582819683842_4982360354497744057_n.jpg	f	0	\N	2026-05-28 20:34:47.906393
57	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-703936092_122298283412031231_6813892901719824210_n.jpg	f	0	\N	2026-05-28 20:40:23.172408
58	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-702516413_122298281930031231_5652612590010072951_n.jpg	f	0	\N	2026-05-28 20:40:23.172408
59	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-701325238_122298281762031231_7921836770451732115_n.jpg	f	0	\N	2026-05-28 20:40:23.172408
60	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-700658232_122298281924031231_809164236181917593_n.jpg	f	0	\N	2026-05-28 20:40:23.172408
61	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491265_0.jpg	f	0	\N	2026-05-29 04:54:55.844819
62	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491318_1.jpg	f	0	\N	2026-05-29 04:54:55.844819
63	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491395_2.jpg	f	0	\N	2026-05-29 04:54:55.844819
\.


--
-- TOC entry 4541 (class 0 OID 21372)
-- Dependencies: 254
-- Data for Name: alojamiento_imagen_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento_imagen_bitacora (id_bit, id_old, aloj_old, url_old, principal_old, accion, usuario, fecha) FROM stdin;
1	1	5	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	f	A	postgres	2026-05-28 13:43:52.201578
2	2	5	https://hommi-bucket.s3.amazonaws.com/17798-sala.jpg	f	A	postgres	2026-05-28 13:43:52.201578
3	3	5	https://hommi-bucket.s3.amazonaws.com/17798-cocina.jpg	f	A	postgres	2026-05-28 13:43:52.201578
4	4	5	https://hommi-bucket.s3.amazonaws.com/17798-recamara.jpg	f	A	postgres	2026-05-28 13:43:52.201578
5	5	5	https://hommi-bucket.s3.amazonaws.com/17798-bano.jpg	f	A	postgres	2026-05-28 13:43:52.201578
6	1	5	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	f	C	postgres	2026-05-28 13:48:43.611644
7	1	5	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	t	C	postgres	2026-05-28 13:51:00.731094
8	6	6	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	f	A	postgres	2026-05-28 13:57:57.841161
9	7	6	https://hommi-bucket.s3.amazonaws.com/17798-sala.jpg	f	A	postgres	2026-05-28 13:57:57.841161
10	8	6	https://hommi-bucket.s3.amazonaws.com/17798-cocina.jpg	f	A	postgres	2026-05-28 13:57:57.841161
11	9	6	https://hommi-bucket.s3.amazonaws.com/17798-recamara.jpg	f	A	postgres	2026-05-28 13:57:57.841161
12	10	6	https://hommi-bucket.s3.amazonaws.com/17798-bano.jpg	f	A	postgres	2026-05-28 13:57:57.841161
13	2	5	https://hommi-bucket.s3.amazonaws.com/17798-sala.jpg	f	B	postgres	2026-05-28 14:22:47.09822
14	3	5	https://hommi-bucket.s3.amazonaws.com/17798-cocina.jpg	f	B	postgres	2026-05-28 14:22:47.09822
15	4	5	https://hommi-bucket.s3.amazonaws.com/17798-recamara.jpg	f	B	postgres	2026-05-28 14:22:47.09822
16	5	5	https://hommi-bucket.s3.amazonaws.com/17798-bano.jpg	f	B	postgres	2026-05-28 14:22:47.09822
17	1	5	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	f	B	postgres	2026-05-28 14:22:47.09822
18	11	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	A	postgres	2026-05-28 14:22:47.09822
19	12	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	A	postgres	2026-05-28 14:22:47.09822
20	13	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	A	postgres	2026-05-28 14:22:47.09822
21	11	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	B	postgres	2026-05-28 14:23:28.660759
22	12	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	B	postgres	2026-05-28 14:23:28.660759
23	13	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	B	postgres	2026-05-28 14:23:28.660759
24	14	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	A	postgres	2026-05-28 14:23:28.660759
25	15	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	A	postgres	2026-05-28 14:23:28.660759
26	16	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	A	postgres	2026-05-28 14:23:28.660759
27	14	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	B	postgres	2026-05-28 14:28:40.414681
28	15	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	B	postgres	2026-05-28 14:28:40.414681
29	16	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	B	postgres	2026-05-28 14:28:40.414681
30	17	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	A	postgres	2026-05-28 14:28:40.414681
31	18	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	A	postgres	2026-05-28 14:28:40.414681
32	19	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	A	postgres	2026-05-28 14:28:40.414681
33	17	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-fachada-rematada.jpg	f	B	postgres	2026-05-28 15:04:19.539533
34	18	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-recamara-cama-matrimonial.jpg	f	B	postgres	2026-05-28 15:04:19.539533
35	19	5	https://hommi-bucket.s3.amazonaws.com/17798-NUEVA-bano-remodelado.jpg	f	B	postgres	2026-05-28 15:04:19.539533
36	6	6	https://hommi-bucket.s3.amazonaws.com/17798-fachada.jpg	f	B	postgres	2026-05-28 15:04:26.101314
37	7	6	https://hommi-bucket.s3.amazonaws.com/17798-sala.jpg	f	B	postgres	2026-05-28 15:04:26.101314
38	8	6	https://hommi-bucket.s3.amazonaws.com/17798-cocina.jpg	f	B	postgres	2026-05-28 15:04:26.101314
39	9	6	https://hommi-bucket.s3.amazonaws.com/17798-recamara.jpg	f	B	postgres	2026-05-28 15:04:26.101314
40	10	6	https://hommi-bucket.s3.amazonaws.com/17798-bano.jpg	f	B	postgres	2026-05-28 15:04:26.101314
41	20	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	A	postgres	2026-05-28 17:33:27.030724
42	21	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	A	postgres	2026-05-28 17:33:27.030724
43	20	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	B	postgres	2026-05-28 17:38:35.213019
44	21	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	B	postgres	2026-05-28 17:38:35.213019
45	22	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	A	postgres	2026-05-28 17:38:35.213019
46	23	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	A	postgres	2026-05-28 17:38:35.213019
47	22	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	B	postgres	2026-05-28 17:40:02.045657
48	23	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	B	postgres	2026-05-28 17:40:02.045657
49	24	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	A	postgres	2026-05-28 17:40:02.045657
50	25	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	A	postgres	2026-05-28 17:40:02.045657
51	26	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989997938-casita 3.jpg	f	A	postgres	2026-05-28 17:40:02.045657
52	24	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	B	postgres	2026-05-28 19:48:04.836868
53	25	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	B	postgres	2026-05-28 19:48:04.836868
54	26	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989997938-casita 3.jpg	f	B	postgres	2026-05-28 19:48:04.836868
55	27	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	A	postgres	2026-05-28 19:48:04.836868
56	28	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	A	postgres	2026-05-28 19:48:04.836868
57	29	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989997938-casita 3.jpg	f	A	postgres	2026-05-28 19:48:04.836868
58	27	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita 3.jpg	f	B	postgres	2026-05-28 19:59:09.306165
59	28	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989602434-casita.jpg	f	B	postgres	2026-05-28 19:59:09.306165
60	29	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779989997938-casita 3.jpg	f	B	postgres	2026-05-28 19:59:09.306165
61	30	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-706418720_27613067531618085_5013555152934984228_n.jpg	f	A	postgres	2026-05-28 19:59:09.306165
62	31	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-707153929_27613067481618090_2941206108292505625_n.jpg	f	A	postgres	2026-05-28 19:59:09.306165
63	32	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-707647269_27613067371618101_3913857952057831474_n.jpg	f	A	postgres	2026-05-28 19:59:09.306165
64	33	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-704992628_27613106048280900_7781149382080271252_n.jpg	f	A	postgres	2026-05-28 19:59:09.306165
65	30	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-706418720_27613067531618085_5013555152934984228_n.jpg	f	B	postgres	2026-05-28 20:00:08.008894
66	31	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-707153929_27613067481618090_2941206108292505625_n.jpg	f	B	postgres	2026-05-28 20:00:08.008894
67	32	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-707647269_27613067371618101_3913857952057831474_n.jpg	f	B	postgres	2026-05-28 20:00:08.008894
68	33	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998348518-704992628_27613106048280900_7781149382080271252_n.jpg	f	B	postgres	2026-05-28 20:00:08.008894
69	34	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-705842532_27613067624951409_2393527837274538622_n.jpg	f	A	postgres	2026-05-28 20:00:08.008894
70	35	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-706418720_27613067531618085_5013555152934984228_n.jpg	f	A	postgres	2026-05-28 20:00:08.008894
71	36	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-707153929_27613067481618090_2941206108292505625_n.jpg	f	A	postgres	2026-05-28 20:00:08.008894
72	37	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-707647269_27613067371618101_3913857952057831474_n.jpg	f	A	postgres	2026-05-28 20:00:08.008894
73	38	7	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779998407338-704992628_27613106048280900_7781149382080271252_n.jpg	f	A	postgres	2026-05-28 20:00:08.008894
74	39	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362468-648418965_2162145444559741_3547930168631342592_n.jpg	f	A	postgres	2026-05-28 20:16:03.916979
75	40	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-631094380_2136934903747462_6718159790858064829_n.jpg	f	A	postgres	2026-05-28 20:16:03.916979
76	41	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-630116384_2136934987080787_1118142482020009151_n.jpg	f	A	postgres	2026-05-28 20:16:03.916979
77	42	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-631351413_2136934890414130_611376936825549861_n.jpg	f	A	postgres	2026-05-28 20:16:03.916979
78	43	8	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999362472-630174419_2136934907080795_4345605258790263222_n.jpg	f	A	postgres	2026-05-28 20:16:03.916979
79	44	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-707506512_122121587955225668_7087787139929331373_n.jpg	f	A	postgres	2026-05-28 20:19:21.313444
80	45	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-708230509_122121584841225668_5271096770750701602_n.jpg	f	A	postgres	2026-05-28 20:19:21.313444
81	46	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-706474750_122121584817225668_7117737402716272745_n.jpg	f	A	postgres	2026-05-28 20:19:21.313444
82	47	9	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999560686-707965191_122121584823225668_6115388325469764297_n.jpg	f	A	postgres	2026-05-28 20:19:21.313444
83	48	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708050067_27299042216357232_8693670525651239924_n.jpg	f	A	postgres	2026-05-28 20:25:57.543505
84	49	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-707678765_27299129519681835_489519341503689465_n.jpg	f	A	postgres	2026-05-28 20:25:57.543505
85	50	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708512865_27299042163023904_6851296875013535707_n.jpg	f	A	postgres	2026-05-28 20:25:57.543505
86	51	10	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1779999956952-708089008_27299042176357236_1061619870135528081_n.jpg	f	A	postgres	2026-05-28 20:25:57.543505
87	52	11	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000243317-702501947_122124658845193682_5501888236810589527_n.jpg	f	A	postgres	2026-05-28 20:30:43.88291
88	53	11	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000243317-702652346_122124658785193682_7455427767829731317_n.jpg	f	A	postgres	2026-05-28 20:30:43.88291
89	54	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-598759592_854837913930981_6464727413039016216_n.jpg	f	A	postgres	2026-05-28 20:34:47.906393
90	55	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-597976265_1385321216299902_4387777901305033276_n.jpg	f	A	postgres	2026-05-28 20:34:47.906393
91	56	12	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000487271-706971782_767582819683842_4982360354497744057_n.jpg	f	A	postgres	2026-05-28 20:34:47.906393
92	57	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-703936092_122298283412031231_6813892901719824210_n.jpg	f	A	postgres	2026-05-28 20:40:23.172408
93	58	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-702516413_122298281930031231_5652612590010072951_n.jpg	f	A	postgres	2026-05-28 20:40:23.172408
94	59	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-701325238_122298281762031231_7921836770451732115_n.jpg	f	A	postgres	2026-05-28 20:40:23.172408
95	60	13	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780000822416-700658232_122298281924031231_809164236181917593_n.jpg	f	A	postgres	2026-05-28 20:40:23.172408
96	61	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491265_0.jpg	f	A	postgres	2026-05-29 04:54:55.844819
97	62	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491318_1.jpg	f	A	postgres	2026-05-29 04:54:55.844819
98	63	14	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780030490792-alojamiento_1780030491395_2.jpg	f	A	postgres	2026-05-29 04:54:55.844819
99	64	15	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780297856636-Infografia_Politica_de_Igualdad_TecNM.jpg	f	A	postgres	2026-06-01 07:10:57.323831
100	64	15	https://hommi-alojamientos-imagenes.s3.us-east-2.amazonaws.com/1780297856636-Infografia_Politica_de_Igualdad_TecNM.jpg	f	B	postgres	2026-06-01 07:11:16.132054
\.


--
-- TOC entry 4521 (class 0 OID 21254)
-- Dependencies: 233
-- Data for Name: alojamiento_servicio; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento_servicio (alojamiento_id, servicio_id) FROM stdin;
7	1
7	2
7	3
14	4
\.


--
-- TOC entry 4539 (class 0 OID 21354)
-- Dependencies: 251
-- Data for Name: alojamiento_servicio_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alojamiento_servicio_bitacora (id_bit, id_aloj_old, id_serv_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4517 (class 0 OID 21206)
-- Dependencies: 229
-- Data for Name: arrendador; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.arrendador (id_usuario, telefono, estado_verificacion) FROM stdin;
1	4775924827	f
2	4428518422	f
5	81816151345	f
7	4423434459	f
\.


--
-- TOC entry 4533 (class 0 OID 21322)
-- Dependencies: 245
-- Data for Name: arrendador_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.arrendador_bitacora (id_bit, id_old, tel_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4511 (class 0 OID 21157)
-- Dependencies: 223
-- Data for Name: cat_disponibilidad; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cat_disponibilidad (id_catdispon, disponibilidad) FROM stdin;
1	Disponible
2	Ocupado
3	Mantenimiento
\.


--
-- TOC entry 4525 (class 0 OID 21282)
-- Dependencies: 237
-- Data for Name: cat_disponibilidad_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cat_disponibilidad_bitacora (id_bit, id_old, val_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4509 (class 0 OID 21148)
-- Dependencies: 221
-- Data for Name: cat_sexo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cat_sexo (id_catsexo, sexo) FROM stdin;
1	Hombre
2	Mujer
\.


--
-- TOC entry 4523 (class 0 OID 21272)
-- Dependencies: 235
-- Data for Name: cat_sexo_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cat_sexo_bitacora (id_bit, id_old, val_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4516 (class 0 OID 21189)
-- Dependencies: 228
-- Data for Name: estudiante; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.estudiante (id_usuario, id_catsexo, universidad) FROM stdin;
4	2	itq
6	1	Example University
\.


--
-- TOC entry 4531 (class 0 OID 21312)
-- Dependencies: 243
-- Data for Name: estudiante_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.estudiante_bitacora (id_bit, id_old, univ_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4513 (class 0 OID 21166)
-- Dependencies: 225
-- Data for Name: servicio; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.servicio (id_servicio, nombre, descripcion) FROM stdin;
1	Internet	WiFi alta velocidad
2	Agua	Servicio incluido
3	Luz	Servicio incluido
4	Gas	Servicio incluido
\.


--
-- TOC entry 4527 (class 0 OID 21292)
-- Dependencies: 239
-- Data for Name: servicio_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.servicio_bitacora (id_bit, id_old, val_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4515 (class 0 OID 21177)
-- Dependencies: 227
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario (id_usuario, nombre, correo, contrasena) FROM stdin;
1	emanuel	agarrachile@juegaconel.com	12345678
2	karen	danakaren44@gmail.com	12345678
3	Admin	admin@admin.com	12345678
4	dana	danakaren@gmail.com	12345678
5	prueba	pruebaA@gmail.com	12345678
6	John Doe	john.doe@example.com	password123
7	alicia 	aliciaprietous@outlook.com.mx	5E5kyhCNY!RDtRX
\.


--
-- TOC entry 4529 (class 0 OID 21302)
-- Dependencies: 241
-- Data for Name: usuario_bitacora; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario_bitacora (id_bit, id_old, nombre_old, correo_old, accion, usuario, fecha) FROM stdin;
\.


--
-- TOC entry 4566 (class 0 OID 0)
-- Dependencies: 246
-- Name: administrador_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.administrador_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4567 (class 0 OID 0)
-- Dependencies: 248
-- Name: alojamiento_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alojamiento_bitacora_id_bit_seq', 26, true);


--
-- TOC entry 4568 (class 0 OID 0)
-- Dependencies: 231
-- Name: alojamiento_id_alojamiento_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alojamiento_id_alojamiento_seq', 15, true);


--
-- TOC entry 4569 (class 0 OID 0)
-- Dependencies: 253
-- Name: alojamiento_imagen_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alojamiento_imagen_bitacora_id_bit_seq', 100, true);


--
-- TOC entry 4570 (class 0 OID 0)
-- Dependencies: 255
-- Name: alojamiento_imagen_id_imagen_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alojamiento_imagen_id_imagen_seq', 64, true);


--
-- TOC entry 4571 (class 0 OID 0)
-- Dependencies: 250
-- Name: alojamiento_servicio_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alojamiento_servicio_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4572 (class 0 OID 0)
-- Dependencies: 244
-- Name: arrendador_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.arrendador_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4573 (class 0 OID 0)
-- Dependencies: 236
-- Name: cat_disponibilidad_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cat_disponibilidad_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4574 (class 0 OID 0)
-- Dependencies: 222
-- Name: cat_disponibilidad_id_catdispon_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cat_disponibilidad_id_catdispon_seq', 1, false);


--
-- TOC entry 4575 (class 0 OID 0)
-- Dependencies: 234
-- Name: cat_sexo_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cat_sexo_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4576 (class 0 OID 0)
-- Dependencies: 220
-- Name: cat_sexo_id_catsexo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cat_sexo_id_catsexo_seq', 2, true);


--
-- TOC entry 4577 (class 0 OID 0)
-- Dependencies: 242
-- Name: estudiante_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.estudiante_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4578 (class 0 OID 0)
-- Dependencies: 238
-- Name: servicio_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.servicio_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4579 (class 0 OID 0)
-- Dependencies: 224
-- Name: servicio_id_servicio_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.servicio_id_servicio_seq', 4, true);


--
-- TOC entry 4580 (class 0 OID 0)
-- Dependencies: 240
-- Name: usuario_bitacora_id_bit_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_bitacora_id_bit_seq', 1, false);


--
-- TOC entry 4581 (class 0 OID 0)
-- Dependencies: 226
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_id_usuario_seq', 7, true);


--
-- TOC entry 4339 (class 2606 OID 21340)
-- Name: administrador_bitacora administrador_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.administrador_bitacora
    ADD CONSTRAINT administrador_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4321 (class 2606 OID 21224)
-- Name: administrador administrador_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.administrador
    ADD CONSTRAINT administrador_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4341 (class 2606 OID 21352)
-- Name: alojamiento_bitacora alojamiento_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_bitacora
    ADD CONSTRAINT alojamiento_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4345 (class 2606 OID 21380)
-- Name: alojamiento_imagen_bitacora alojamiento_imagen_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_imagen_bitacora
    ADD CONSTRAINT alojamiento_imagen_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4347 (class 2606 OID 21397)
-- Name: alojamiento_imagen alojamiento_imagen_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_imagen
    ADD CONSTRAINT alojamiento_imagen_pkey PRIMARY KEY (id_imagen);


--
-- TOC entry 4323 (class 2606 OID 21243)
-- Name: alojamiento alojamiento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento
    ADD CONSTRAINT alojamiento_pkey PRIMARY KEY (id_alojamiento);


--
-- TOC entry 4343 (class 2606 OID 21362)
-- Name: alojamiento_servicio_bitacora alojamiento_servicio_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_servicio_bitacora
    ADD CONSTRAINT alojamiento_servicio_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4325 (class 2606 OID 21260)
-- Name: alojamiento_servicio alojamiento_servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_servicio
    ADD CONSTRAINT alojamiento_servicio_pkey PRIMARY KEY (alojamiento_id, servicio_id);


--
-- TOC entry 4337 (class 2606 OID 21330)
-- Name: arrendador_bitacora arrendador_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.arrendador_bitacora
    ADD CONSTRAINT arrendador_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4319 (class 2606 OID 21213)
-- Name: arrendador arrendador_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.arrendador
    ADD CONSTRAINT arrendador_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4329 (class 2606 OID 21290)
-- Name: cat_disponibilidad_bitacora cat_disponibilidad_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_disponibilidad_bitacora
    ADD CONSTRAINT cat_disponibilidad_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4309 (class 2606 OID 21164)
-- Name: cat_disponibilidad cat_disponibilidad_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_disponibilidad
    ADD CONSTRAINT cat_disponibilidad_pkey PRIMARY KEY (id_catdispon);


--
-- TOC entry 4327 (class 2606 OID 21280)
-- Name: cat_sexo_bitacora cat_sexo_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_sexo_bitacora
    ADD CONSTRAINT cat_sexo_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4307 (class 2606 OID 21155)
-- Name: cat_sexo cat_sexo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cat_sexo
    ADD CONSTRAINT cat_sexo_pkey PRIMARY KEY (id_catsexo);


--
-- TOC entry 4335 (class 2606 OID 21320)
-- Name: estudiante_bitacora estudiante_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante_bitacora
    ADD CONSTRAINT estudiante_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4317 (class 2606 OID 21195)
-- Name: estudiante estudiante_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4331 (class 2606 OID 21300)
-- Name: servicio_bitacora servicio_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicio_bitacora
    ADD CONSTRAINT servicio_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4311 (class 2606 OID 21175)
-- Name: servicio servicio_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.servicio
    ADD CONSTRAINT servicio_pkey PRIMARY KEY (id_servicio);


--
-- TOC entry 4333 (class 2606 OID 21310)
-- Name: usuario_bitacora usuario_bitacora_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario_bitacora
    ADD CONSTRAINT usuario_bitacora_pkey PRIMARY KEY (id_bit);


--
-- TOC entry 4313 (class 2606 OID 21188)
-- Name: usuario usuario_correo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_correo_key UNIQUE (correo);


--
-- TOC entry 4315 (class 2606 OID 21186)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4348 (class 1259 OID 21403)
-- Name: uix_aloj_img_principal; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uix_aloj_img_principal ON public.alojamiento_imagen USING btree (alojamiento_id) WHERE (es_principal = true);


--
-- TOC entry 4358 (class 2620 OID 21369)
-- Name: alojamiento tr_aloj_auditoria; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tr_aloj_auditoria AFTER INSERT OR DELETE OR UPDATE ON public.alojamiento FOR EACH ROW EXECUTE FUNCTION public.fn_auditoria_alojamiento();


--
-- TOC entry 4359 (class 2620 OID 21404)
-- Name: alojamiento_imagen tr_aloj_img_auditoria; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER tr_aloj_img_auditoria AFTER INSERT OR DELETE OR UPDATE ON public.alojamiento_imagen FOR EACH ROW EXECUTE FUNCTION public.fn_auditoria_alojamiento_imagen();


--
-- TOC entry 4352 (class 2606 OID 21225)
-- Name: administrador administrador_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.administrador
    ADD CONSTRAINT administrador_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 4353 (class 2606 OID 21244)
-- Name: alojamiento alojamiento_arrendador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento
    ADD CONSTRAINT alojamiento_arrendador_id_fkey FOREIGN KEY (arrendador_id) REFERENCES public.arrendador(id_usuario) ON DELETE SET NULL;


--
-- TOC entry 4354 (class 2606 OID 21249)
-- Name: alojamiento alojamiento_disponibilidad_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento
    ADD CONSTRAINT alojamiento_disponibilidad_id_fkey FOREIGN KEY (disponibilidad_id) REFERENCES public.cat_disponibilidad(id_catdispon);


--
-- TOC entry 4357 (class 2606 OID 21398)
-- Name: alojamiento_imagen alojamiento_imagen_alojamiento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_imagen
    ADD CONSTRAINT alojamiento_imagen_alojamiento_id_fkey FOREIGN KEY (alojamiento_id) REFERENCES public.alojamiento(id_alojamiento) ON DELETE CASCADE;


--
-- TOC entry 4355 (class 2606 OID 21261)
-- Name: alojamiento_servicio alojamiento_servicio_alojamiento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_servicio
    ADD CONSTRAINT alojamiento_servicio_alojamiento_id_fkey FOREIGN KEY (alojamiento_id) REFERENCES public.alojamiento(id_alojamiento) ON DELETE CASCADE;


--
-- TOC entry 4356 (class 2606 OID 21266)
-- Name: alojamiento_servicio alojamiento_servicio_servicio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alojamiento_servicio
    ADD CONSTRAINT alojamiento_servicio_servicio_id_fkey FOREIGN KEY (servicio_id) REFERENCES public.servicio(id_servicio) ON DELETE CASCADE;


--
-- TOC entry 4351 (class 2606 OID 21214)
-- Name: arrendador arrendador_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.arrendador
    ADD CONSTRAINT arrendador_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 4349 (class 2606 OID 21201)
-- Name: estudiante estudiante_id_catsexo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_id_catsexo_fkey FOREIGN KEY (id_catsexo) REFERENCES public.cat_sexo(id_catsexo);


--
-- TOC entry 4350 (class 2606 OID 21196)
-- Name: estudiante estudiante_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.estudiante
    ADD CONSTRAINT estudiante_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


-- Completed on 2026-09-02 17:00:08

--
-- PostgreSQL database dump complete
--

\unrestrict MTJmGwwTFWQTdhfH09fvhsWEZQaYeFRsmf4DjKIDwKr7IkLvaKBpmAFUNHSHrA7

