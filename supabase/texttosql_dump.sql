--
-- PostgreSQL database dump
--

\restrict 1zjHndfrI84jYlYVRiTkOlgeXVjUOcPq5uKueZc17WhI5rf5cKJkEeHuaaqa3Zr

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.6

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
-- Name: texttosql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA texttosql;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: budgets; Type: TABLE; Schema: texttosql; Owner: -
--

CREATE TABLE texttosql.budgets (
    budget_id integer NOT NULL,
    department_id integer NOT NULL,
    fiscal_year integer NOT NULL,
    fiscal_quarter integer NOT NULL,
    allocated_amount numeric(16,2) NOT NULL,
    budget_category text NOT NULL,
    CONSTRAINT budgets_fiscal_quarter_check CHECK (((fiscal_quarter >= 1) AND (fiscal_quarter <= 4)))
);


--
-- Name: budgets_budget_id_seq; Type: SEQUENCE; Schema: texttosql; Owner: -
--

CREATE SEQUENCE texttosql.budgets_budget_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: budgets_budget_id_seq; Type: SEQUENCE OWNED BY; Schema: texttosql; Owner: -
--

ALTER SEQUENCE texttosql.budgets_budget_id_seq OWNED BY texttosql.budgets.budget_id;


--
-- Name: departments; Type: TABLE; Schema: texttosql; Owner: -
--

CREATE TABLE texttosql.departments (
    department_id integer NOT NULL,
    department_name text NOT NULL,
    division text NOT NULL,
    cost_center_code text NOT NULL,
    region text NOT NULL,
    head_employee_id integer
);


--
-- Name: departments_department_id_seq; Type: SEQUENCE; Schema: texttosql; Owner: -
--

CREATE SEQUENCE texttosql.departments_department_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: departments_department_id_seq; Type: SEQUENCE OWNED BY; Schema: texttosql; Owner: -
--

ALTER SEQUENCE texttosql.departments_department_id_seq OWNED BY texttosql.departments.department_id;


--
-- Name: employees; Type: TABLE; Schema: texttosql; Owner: -
--

CREATE TABLE texttosql.employees (
    employee_id integer NOT NULL,
    full_name text NOT NULL,
    department_id integer NOT NULL,
    job_title text NOT NULL,
    employment_type text NOT NULL,
    monthly_salary numeric(14,2) NOT NULL,
    hire_date date NOT NULL,
    termination_date date,
    CONSTRAINT employees_employment_type_check CHECK ((employment_type = ANY (ARRAY['full_time'::text, 'contract'::text, 'intern'::text])))
);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE; Schema: texttosql; Owner: -
--

CREATE SEQUENCE texttosql.employees_employee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: employees_employee_id_seq; Type: SEQUENCE OWNED BY; Schema: texttosql; Owner: -
--

ALTER SEQUENCE texttosql.employees_employee_id_seq OWNED BY texttosql.employees.employee_id;


--
-- Name: revenue_targets; Type: TABLE; Schema: texttosql; Owner: -
--

CREATE TABLE texttosql.revenue_targets (
    target_id integer NOT NULL,
    department_id integer NOT NULL,
    fiscal_year integer NOT NULL,
    fiscal_quarter integer NOT NULL,
    target_amount numeric(16,2) NOT NULL,
    CONSTRAINT revenue_targets_fiscal_quarter_check CHECK (((fiscal_quarter >= 1) AND (fiscal_quarter <= 4)))
);


--
-- Name: revenue_targets_target_id_seq; Type: SEQUENCE; Schema: texttosql; Owner: -
--

CREATE SEQUENCE texttosql.revenue_targets_target_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: revenue_targets_target_id_seq; Type: SEQUENCE OWNED BY; Schema: texttosql; Owner: -
--

ALTER SEQUENCE texttosql.revenue_targets_target_id_seq OWNED BY texttosql.revenue_targets.target_id;


--
-- Name: transactions; Type: TABLE; Schema: texttosql; Owner: -
--

CREATE TABLE texttosql.transactions (
    transaction_id integer NOT NULL,
    department_id integer NOT NULL,
    transaction_type text NOT NULL,
    category text NOT NULL,
    amount numeric(16,2) NOT NULL,
    currency text DEFAULT 'IDR'::text NOT NULL,
    transaction_date date NOT NULL,
    approved_by_employee_id integer,
    CONSTRAINT transactions_transaction_type_check CHECK ((transaction_type = ANY (ARRAY['expense'::text, 'revenue'::text])))
);


--
-- Name: transactions_transaction_id_seq; Type: SEQUENCE; Schema: texttosql; Owner: -
--

CREATE SEQUENCE texttosql.transactions_transaction_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: transactions_transaction_id_seq; Type: SEQUENCE OWNED BY; Schema: texttosql; Owner: -
--

ALTER SEQUENCE texttosql.transactions_transaction_id_seq OWNED BY texttosql.transactions.transaction_id;


--
-- Name: budgets budget_id; Type: DEFAULT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.budgets ALTER COLUMN budget_id SET DEFAULT nextval('texttosql.budgets_budget_id_seq'::regclass);


--
-- Name: departments department_id; Type: DEFAULT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.departments ALTER COLUMN department_id SET DEFAULT nextval('texttosql.departments_department_id_seq'::regclass);


--
-- Name: employees employee_id; Type: DEFAULT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.employees ALTER COLUMN employee_id SET DEFAULT nextval('texttosql.employees_employee_id_seq'::regclass);


--
-- Name: revenue_targets target_id; Type: DEFAULT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.revenue_targets ALTER COLUMN target_id SET DEFAULT nextval('texttosql.revenue_targets_target_id_seq'::regclass);


--
-- Name: transactions transaction_id; Type: DEFAULT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.transactions ALTER COLUMN transaction_id SET DEFAULT nextval('texttosql.transactions_transaction_id_seq'::regclass);


--
-- Data for Name: budgets; Type: TABLE DATA; Schema: texttosql; Owner: -
--

COPY texttosql.budgets (budget_id, department_id, fiscal_year, fiscal_quarter, allocated_amount, budget_category) FROM stdin;
1	1	2023	1	625485000.00	headcount
2	1	2023	1	160725000.00	travel
3	1	2023	1	554493000.00	software
4	1	2023	1	717072000.00	marketing
5	1	2023	1	556783000.00	opex
6	1	2023	2	299603000.00	marketing
7	1	2023	2	319002000.00	travel
8	1	2023	2	399916000.00	opex
9	1	2023	2	615277000.00	headcount
10	1	2023	2	696350000.00	software
11	1	2023	3	738724000.00	opex
12	1	2023	3	787036000.00	marketing
13	1	2023	3	158788000.00	travel
14	1	2023	4	782924000.00	software
15	1	2023	4	644208000.00	headcount
16	1	2023	4	668514000.00	marketing
17	1	2023	4	347263000.00	opex
18	1	2024	1	241038000.00	opex
19	1	2024	1	462836000.00	software
20	1	2024	1	756717000.00	marketing
21	1	2024	1	604783000.00	travel
22	1	2024	1	563008000.00	headcount
23	1	2024	2	461338000.00	travel
24	1	2024	2	346220000.00	opex
25	1	2024	2	542669000.00	headcount
26	1	2024	2	344600000.00	marketing
27	1	2024	3	166776000.00	travel
28	1	2024	3	570457000.00	opex
29	1	2024	3	614989000.00	software
30	1	2024	3	587151000.00	headcount
31	1	2024	4	736883000.00	travel
32	1	2024	4	571203000.00	headcount
33	1	2025	1	456475000.00	headcount
34	1	2025	1	122440000.00	travel
35	1	2025	1	660871000.00	software
36	1	2025	1	67629000.00	opex
37	1	2025	2	205316000.00	marketing
38	1	2025	2	670742000.00	opex
39	1	2025	3	389450000.00	opex
40	1	2025	3	139215000.00	marketing
41	1	2025	4	307377000.00	travel
42	1	2025	4	331187000.00	opex
43	1	2025	4	277840000.00	marketing
44	1	2025	4	514443000.00	headcount
45	2	2023	1	424996000.00	software
46	2	2023	1	313623000.00	opex
47	2	2023	1	241837000.00	marketing
48	2	2023	1	405198000.00	headcount
49	2	2023	1	648374000.00	travel
50	2	2023	2	761842000.00	travel
51	2	2023	2	563636000.00	marketing
52	2	2023	3	772076000.00	travel
53	2	2023	3	619287000.00	opex
54	2	2023	4	457801000.00	travel
55	2	2023	4	112224000.00	marketing
56	2	2024	1	611789000.00	travel
57	2	2024	1	231034000.00	software
58	2	2024	2	510288000.00	opex
59	2	2024	2	121215000.00	marketing
60	2	2024	2	562868000.00	headcount
61	2	2024	2	495072000.00	travel
62	2	2024	2	556432000.00	software
63	2	2024	3	101825000.00	software
64	2	2024	3	185925000.00	travel
65	2	2024	4	239903000.00	software
66	2	2024	4	138251000.00	travel
67	2	2024	4	437552000.00	marketing
68	2	2024	4	180439000.00	opex
69	2	2025	1	370049000.00	marketing
70	2	2025	1	565106000.00	headcount
71	2	2025	1	776424000.00	opex
72	2	2025	1	107615000.00	travel
73	2	2025	1	411610000.00	software
74	2	2025	2	655102000.00	opex
75	2	2025	2	729057000.00	travel
76	2	2025	2	629347000.00	marketing
77	2	2025	3	217567000.00	marketing
78	2	2025	3	699174000.00	headcount
79	2	2025	4	173325000.00	headcount
80	2	2025	4	148999000.00	travel
81	2	2025	4	784098000.00	marketing
82	2	2025	4	503904000.00	opex
83	2	2025	4	67759000.00	software
84	3	2023	1	363968000.00	marketing
85	3	2023	1	75153000.00	travel
86	3	2023	1	377218000.00	opex
87	3	2023	1	576536000.00	headcount
88	3	2023	1	100204000.00	software
89	3	2023	2	405969000.00	marketing
90	3	2023	2	430335000.00	software
91	3	2023	3	171496000.00	headcount
92	3	2023	3	477815000.00	opex
93	3	2023	3	548481000.00	travel
94	3	2023	4	100114000.00	software
95	3	2023	4	642499000.00	marketing
96	3	2023	4	189133000.00	travel
97	3	2023	4	359942000.00	headcount
98	3	2023	4	469750000.00	opex
99	3	2024	1	149911000.00	headcount
100	3	2024	1	576105000.00	software
101	3	2024	1	58395000.00	travel
102	3	2024	2	134564000.00	software
103	3	2024	2	549433000.00	opex
104	3	2024	3	289647000.00	marketing
105	3	2024	3	232757000.00	headcount
106	3	2024	4	409051000.00	headcount
107	3	2024	4	124285000.00	software
108	3	2024	4	340893000.00	marketing
109	3	2024	4	525047000.00	travel
110	3	2024	4	456052000.00	opex
111	3	2025	1	693384000.00	headcount
112	3	2025	1	159052000.00	software
113	3	2025	2	474618000.00	travel
114	3	2025	2	235301000.00	opex
115	3	2025	3	614278000.00	marketing
116	3	2025	3	82182000.00	headcount
117	3	2025	3	290366000.00	travel
118	3	2025	3	345972000.00	software
119	3	2025	3	194454000.00	opex
120	3	2025	4	611456000.00	travel
121	3	2025	4	145495000.00	software
122	3	2025	4	511172000.00	marketing
123	3	2025	4	642851000.00	opex
124	4	2023	1	629824000.00	headcount
125	4	2023	1	374556000.00	software
126	4	2023	1	73186000.00	marketing
127	4	2023	1	99750000.00	travel
128	4	2023	1	113632000.00	opex
129	4	2023	2	344951000.00	opex
130	4	2023	2	398380000.00	marketing
131	4	2023	2	655109000.00	headcount
132	4	2023	3	433580000.00	marketing
133	4	2023	3	339570000.00	software
134	4	2023	3	703369000.00	headcount
135	4	2023	3	566339000.00	travel
136	4	2023	4	568568000.00	travel
137	4	2023	4	781420000.00	marketing
138	4	2023	4	449554000.00	opex
139	4	2024	1	750621000.00	marketing
140	4	2024	1	706064000.00	software
141	4	2024	2	474511000.00	marketing
142	4	2024	2	311385000.00	software
143	4	2024	2	279761000.00	opex
144	4	2024	3	498320000.00	software
145	4	2024	3	552263000.00	travel
146	4	2024	3	191265000.00	headcount
147	4	2024	3	509790000.00	marketing
148	4	2024	4	564485000.00	marketing
149	4	2024	4	584466000.00	headcount
150	4	2024	4	464677000.00	software
151	4	2025	1	593445000.00	travel
152	4	2025	1	707109000.00	headcount
153	4	2025	1	528947000.00	opex
154	4	2025	2	715455000.00	software
155	4	2025	2	657183000.00	marketing
156	4	2025	2	331249000.00	opex
157	4	2025	3	159755000.00	travel
158	4	2025	3	504488000.00	marketing
159	4	2025	3	239402000.00	software
160	4	2025	3	774885000.00	headcount
161	4	2025	3	659836000.00	opex
162	4	2025	4	391070000.00	opex
163	4	2025	4	793140000.00	software
164	4	2025	4	487688000.00	travel
165	4	2025	4	257819000.00	headcount
166	4	2025	4	475590000.00	marketing
167	5	2023	1	521085000.00	marketing
168	5	2023	1	417170000.00	opex
169	5	2023	1	131059000.00	headcount
170	5	2023	2	142187000.00	travel
171	5	2023	2	620093000.00	marketing
172	5	2023	2	795642000.00	opex
173	5	2023	2	80776000.00	software
174	5	2023	2	102710000.00	headcount
175	5	2023	3	145567000.00	software
176	5	2023	3	121918000.00	marketing
177	5	2023	4	133574000.00	headcount
178	5	2023	4	782627000.00	opex
179	5	2023	4	589679000.00	marketing
180	5	2023	4	263141000.00	travel
181	5	2023	4	230510000.00	software
182	5	2024	1	315164000.00	software
183	5	2024	1	227272000.00	marketing
184	5	2024	1	67216000.00	travel
185	5	2024	2	456283000.00	headcount
186	5	2024	2	63080000.00	software
187	5	2024	2	170297000.00	travel
188	5	2024	2	478430000.00	opex
189	5	2024	3	684037000.00	travel
190	5	2024	3	215730000.00	opex
191	5	2024	3	394630000.00	software
192	5	2024	3	174232000.00	marketing
193	5	2024	4	52376000.00	headcount
194	5	2024	4	553371000.00	marketing
195	5	2024	4	376395000.00	opex
196	5	2025	1	356401000.00	travel
197	5	2025	1	383100000.00	headcount
198	5	2025	1	162789000.00	opex
199	5	2025	1	716089000.00	marketing
200	5	2025	1	687940000.00	software
201	5	2025	2	642191000.00	opex
202	5	2025	2	442952000.00	marketing
203	5	2025	2	291560000.00	software
204	5	2025	2	424274000.00	headcount
205	5	2025	2	511728000.00	travel
206	5	2025	3	500715000.00	software
207	5	2025	3	574197000.00	headcount
208	5	2025	3	333248000.00	travel
209	5	2025	3	641052000.00	opex
210	5	2025	3	205348000.00	marketing
211	5	2025	4	586200000.00	marketing
212	5	2025	4	723839000.00	travel
213	5	2025	4	334583000.00	headcount
214	5	2025	4	708298000.00	opex
215	1	2026	1	739488000.00	marketing
216	1	2026	1	334169000.00	travel
217	1	2026	1	449868000.00	software
218	1	2026	1	506393000.00	headcount
219	1	2026	2	264588000.00	marketing
220	1	2026	2	763077000.00	headcount
221	2	2026	1	355465000.00	opex
222	2	2026	1	407714000.00	travel
223	2	2026	1	770692000.00	software
224	2	2026	2	384181000.00	opex
225	2	2026	2	491568000.00	software
226	3	2026	1	382835000.00	travel
227	3	2026	1	744263000.00	opex
228	3	2026	2	59906000.00	software
229	3	2026	2	270849000.00	travel
230	3	2026	2	128763000.00	opex
231	3	2026	2	605370000.00	headcount
232	4	2026	1	303795000.00	software
233	4	2026	1	144750000.00	headcount
234	4	2026	2	368799000.00	headcount
235	4	2026	2	313056000.00	travel
236	4	2026	2	238115000.00	software
237	4	2026	2	140852000.00	opex
238	5	2026	1	487723000.00	opex
239	5	2026	1	504928000.00	software
240	5	2026	1	134382000.00	marketing
241	5	2026	1	661164000.00	headcount
242	5	2026	1	249211000.00	travel
243	5	2026	2	95313000.00	marketing
244	5	2026	2	782847000.00	opex
245	5	2026	2	796807000.00	software
\.


--
-- Data for Name: departments; Type: TABLE DATA; Schema: texttosql; Owner: -
--

COPY texttosql.departments (department_id, department_name, division, cost_center_code, region, head_employee_id) FROM stdin;
1	Sales Regional	Sales	CC-SAL-101	APAC	6
2	Engineering Regional	Engineering	CC-ENG-102	APAC	31
3	Operations Indonesia	Operations	CC-OPE-103	NA	52
4	Marketing Indonesia	Marketing	CC-MAR-104	NA	74
5	Finance Regional	Finance	CC-FIN-105	APAC	91
\.


--
-- Data for Name: employees; Type: TABLE DATA; Schema: texttosql; Owner: -
--

COPY texttosql.employees (employee_id, full_name, department_id, job_title, employment_type, monthly_salary, hire_date, termination_date) FROM stdin;
1	Balidin Dongoran, S.T.	1	Account Executive	full_time	21645000.00	2023-05-15	2023-11-16
2	Darmana Mandala	1	Sales Manager	full_time	22713000.00	2024-02-24	\N
3	Ciaobella Wastuti, M.Pd	1	Sales Manager	contract	8175000.00	2023-07-09	\N
4	Lantar Anggraini	1	SDR	full_time	13813000.00	2024-11-30	\N
5	Among Iswahyudi	1	SDR	full_time	17287000.00	2021-07-29	2022-02-03
6	Daruna Mayasari	1	Regional Sales Director	full_time	34274000.00	2025-07-11	\N
7	Cut Putri Napitupulu	1	SDR	contract	24700000.00	2021-06-11	\N
8	Sadina Palastri, S.Farm	1	SDR	full_time	25854000.00	2024-03-28	\N
9	Ikin Rahmawati	1	Regional Sales Director	contract	18263000.00	2021-06-13	\N
10	Yessi Ardianto	1	SDR	full_time	17592000.00	2024-07-25	\N
11	KH. Capa Anggraini, S.Psi	1	Sales Manager	full_time	24447000.00	2024-12-08	\N
12	Eva Pratama	1	Sales Manager	full_time	18245000.00	2023-12-30	\N
13	Tgk. Baktiono Iswahyudi, S.Sos	1	Account Executive	full_time	9510000.00	2024-11-03	\N
14	Gatot Situmorang	1	SDR	full_time	13697000.00	2025-07-07	\N
15	Tgk. Yani Gunawan	1	Regional Sales Director	full_time	32693000.00	2022-03-12	\N
16	Michelle Nasyiah, S.IP	1	SDR	full_time	23157000.00	2021-10-20	\N
17	Cindy Puspasari	1	Sales Manager	contract	18784000.00	2025-03-10	\N
18	Yance Utami	1	Account Executive	full_time	9272000.00	2021-10-11	\N
19	dr. Ratih Nababan	1	Account Executive	full_time	19398000.00	2021-11-10	\N
20	Betania Gunawan, S.H.	1	Account Executive	intern	22286000.00	2023-02-28	\N
21	T. Bahuwirya Pradipta, S.IP	1	SDR	full_time	22498000.00	2024-10-25	\N
22	Indah Hasanah	1	Regional Sales Director	full_time	19739000.00	2025-04-24	\N
23	Rafid Utama, S.E.	1	Sales Manager	contract	15112000.00	2021-01-07	\N
24	Kamila Pranowo	1	Sales Manager	contract	16058000.00	2023-11-06	\N
25	Emas Zulaika, S.Pt	1	Account Executive	full_time	33744000.00	2021-11-10	\N
26	Hj. Ella Nasyidah	1	SDR	full_time	33086000.00	2024-05-11	\N
27	Hesti Marpaung, M.M.	1	Regional Sales Director	contract	10313000.00	2022-05-06	2024-03-06
28	Humaira Uyainah	2	Senior Engineer	full_time	33772000.00	2025-04-07	\N
29	Puti Prasetya, S.Psi	2	Senior Engineer	full_time	43824000.00	2022-06-27	\N
30	Cut Ghaliyati Firmansyah, S.Psi	2	DevOps Engineer	intern	33446000.00	2024-12-31	\N
31	Hasna Haryanto	2	Software Engineer	full_time	14113000.00	2023-11-26	\N
32	Vino Purnawati	2	Software Engineer	full_time	12237000.00	2024-04-19	\N
33	Iriana Prabowo, M.Kom.	2	Senior Engineer	contract	14338000.00	2022-04-14	2022-08-14
34	Syahrini Haryanti	2	DevOps Engineer	full_time	16366000.00	2022-07-25	\N
35	Eman Mandala	2	Software Engineer	contract	18284000.00	2022-05-13	\N
36	Panca Purwanti	2	Software Engineer	full_time	27412000.00	2024-09-11	\N
37	T. Pangeran Padmasari	2	Engineering Manager	full_time	14000000.00	2024-10-11	\N
38	Restu Wacana	2	DevOps Engineer	full_time	18277000.00	2025-06-28	\N
39	Gawati Mandala	2	Software Engineer	full_time	20244000.00	2021-10-15	\N
40	drg. Bakijan Hardiansyah	2	Software Engineer	contract	15231000.00	2023-06-27	\N
41	Puti Eva Utami, S.E.	2	DevOps Engineer	contract	17488000.00	2021-07-11	\N
42	Ir. Indra Riyanti, S.Pt	2	DevOps Engineer	full_time	13935000.00	2023-09-13	\N
43	Kezia Riyanti	2	DevOps Engineer	full_time	37874000.00	2021-01-05	\N
44	Paris Ramadan	2	DevOps Engineer	intern	44849000.00	2022-08-08	\N
45	Dt. Maman Latupono	2	Software Engineer	full_time	13930000.00	2021-11-14	\N
46	Timbul Nasyiah, S.T.	2	Senior Engineer	full_time	27734000.00	2025-03-12	\N
47	Ir. Ganep Kusumo, S.Pd	3	Operations Analyst	full_time	8223000.00	2023-11-07	2024-08-13
48	Endah Hasanah	3	Logistics Coordinator	full_time	17701000.00	2023-04-07	2025-02-08
49	Xanana Saptono	3	Operations Manager	full_time	16410000.00	2021-06-17	\N
50	KH. Cemani Mayasari	3	Operations Analyst	full_time	11781000.00	2022-02-23	\N
51	Tedi Utami	3	Operations Analyst	full_time	23722000.00	2024-10-07	\N
52	Zaenab Uyainah	3	Operations Analyst	intern	24930000.00	2021-01-20	\N
53	Drs. Dalimin Mangunsong	3	Operations Analyst	full_time	23799000.00	2024-01-07	\N
54	Vanesa Marpaung	3	Logistics Coordinator	full_time	14887000.00	2025-12-06	\N
55	KH. Virman Nuraini	3	Logistics Coordinator	intern	21528000.00	2024-12-11	\N
56	Liman Sinaga	3	Operations Analyst	full_time	23772000.00	2021-01-17	\N
57	Anita Kusumo	3	Logistics Coordinator	full_time	8927000.00	2025-12-04	\N
58	Yance Samosir	3	Operations Analyst	full_time	19917000.00	2021-11-15	\N
59	Asmianto Permadi	3	Operations Analyst	full_time	15794000.00	2024-11-08	\N
60	Puti Chelsea Laksita	3	Operations Manager	contract	7794000.00	2021-07-09	\N
61	Puti Vanya Nasyidah, S.E.I	3	Operations Manager	intern	9908000.00	2025-04-29	\N
62	Maryanto Kusmawati	3	Logistics Coordinator	full_time	9014000.00	2024-02-04	\N
63	R.M. Eman Nuraini	3	Operations Analyst	contract	17485000.00	2021-11-02	\N
64	Ir. Lintang Prabowo, M.Pd	3	Operations Analyst	full_time	23182000.00	2023-05-31	\N
65	H. Muhammad Pangestu, S.Pd	4	Growth Analyst	full_time	14427000.00	2022-03-07	\N
66	Salsabila Yulianti	4	Content Strategist	contract	11971000.00	2024-06-25	\N
67	Maida Maryati	4	Marketing Manager	contract	7521000.00	2025-06-27	\N
68	Devi Prayoga	4	Content Strategist	contract	25145000.00	2025-05-22	\N
69	Atma Sirait	4	Marketing Specialist	full_time	15033000.00	2022-07-01	\N
70	Lanjar Puspasari	4	Marketing Manager	full_time	26287000.00	2025-10-25	\N
71	Lanjar Prasetya	4	Content Strategist	contract	11681000.00	2022-09-18	\N
72	Bagus Usamah	4	Marketing Manager	contract	27305000.00	2023-03-28	\N
73	Dartono Hidayat	4	Marketing Manager	full_time	27604000.00	2022-12-21	\N
74	Satya Sitompul	4	Marketing Manager	full_time	27213000.00	2021-02-26	2022-02-18
75	Kamidin Prakasa	4	Growth Analyst	full_time	23515000.00	2021-03-20	2022-09-05
76	Salsabila Laksita	4	Content Strategist	full_time	25890000.00	2024-05-26	\N
77	Kayun Mustofa	4	Content Strategist	full_time	26437000.00	2022-06-06	2023-11-24
78	Queen Permata, M.Kom.	4	Marketing Manager	contract	26336000.00	2023-01-16	\N
79	Purwanto Kusmawati	4	Marketing Manager	full_time	13307000.00	2024-09-20	\N
80	dr. Dadap Kuswoyo, S.IP	4	Content Strategist	full_time	13209000.00	2024-09-27	\N
81	Irfan Thamrin, S.Farm	4	Content Strategist	contract	21224000.00	2022-01-28	\N
82	Nadia Habibi	4	Marketing Manager	full_time	24508000.00	2024-06-14	\N
83	Martani Yuliarti, S.IP	4	Marketing Manager	full_time	19740000.00	2022-08-11	\N
84	Hadi Sirait	4	Content Strategist	full_time	17735000.00	2023-08-11	\N
85	R. Drajat Nababan, S.Kom	4	Marketing Specialist	full_time	20004000.00	2024-09-11	\N
86	drg. Cahyono Anggraini	4	Content Strategist	full_time	13519000.00	2025-08-04	\N
87	Estiawan Hariyah	4	Marketing Specialist	intern	19837000.00	2021-10-29	2022-10-04
88	Taufan Hutagalung	5	Controller	full_time	23804000.00	2023-04-29	\N
89	Yani Pudjiastuti	5	Financial Analyst	full_time	23128000.00	2023-10-10	\N
90	Asirwanda Yulianti	5	Controller	full_time	29075000.00	2025-05-14	\N
91	Dt. Bakiman Prakasa	5	Accountant	contract	10670000.00	2021-04-13	\N
92	Hasim Laksita	5	Finance Manager	full_time	20296000.00	2025-06-30	\N
93	Gabriella Wacana	5	Controller	full_time	23824000.00	2025-03-27	\N
94	Catur Wibowo	5	Controller	full_time	11501000.00	2025-08-29	\N
95	Harsaya Saptono	5	Controller	full_time	22029000.00	2023-07-11	\N
96	KH. Jaeman Suwarno, S.Farm	5	Accountant	full_time	23698000.00	2024-07-07	\N
97	Uchita Puspita, M.Kom.	5	Accountant	contract	9773000.00	2022-07-11	\N
98	Dadap Sihombing	5	Controller	full_time	12707000.00	2022-04-19	\N
99	Asmianto Prastuti	5	Controller	full_time	9370000.00	2023-04-15	\N
100	Puput Halim, S.Psi	5	Controller	full_time	23302000.00	2023-03-09	\N
101	Asirwanda Padmasari	5	Controller	full_time	16580000.00	2023-09-04	2024-11-27
102	Olivia Nuraini	5	Accountant	full_time	21272000.00	2024-01-08	\N
103	Asmianto Melani	5	Finance Manager	full_time	8639000.00	2023-09-27	\N
104	Soleh Nashiruddin	5	Controller	full_time	11631000.00	2024-10-01	\N
105	Legawa Hidayat	5	Financial Analyst	full_time	27952000.00	2021-09-19	\N
106	Setya Prakasa, S.Sos	5	Financial Analyst	full_time	18157000.00	2021-06-21	\N
107	Wardaya Purnawati	5	Controller	full_time	15191000.00	2022-06-17	\N
108	Labuh Riyanti	5	Financial Analyst	contract	13550000.00	2022-07-24	\N
109	Lukman Hutapea	5	Accountant	full_time	28942000.00	2023-08-22	2025-05-25
110	Sakura Padmasari	5	Accountant	full_time	8683000.00	2024-08-24	\N
111	Drs. Iriana Rajata	5	Controller	full_time	13248000.00	2022-02-13	\N
112	Mulyono Sihotang	5	Finance Manager	full_time	13637000.00	2024-10-03	2025-08-12
\.


--
-- Data for Name: revenue_targets; Type: TABLE DATA; Schema: texttosql; Owner: -
--

COPY texttosql.revenue_targets (target_id, department_id, fiscal_year, fiscal_quarter, target_amount) FROM stdin;
1	1	2023	1	2889834000.00
2	1	2023	2	2122178000.00
3	1	2023	3	1777266000.00
4	1	2023	4	2007336000.00
5	1	2024	1	381146000.00
6	1	2024	2	2196595000.00
7	1	2024	3	261262000.00
8	1	2024	4	1800638000.00
9	1	2025	1	1206658000.00
10	1	2025	2	257384000.00
11	1	2025	3	1421617000.00
12	1	2025	4	1446917000.00
13	2	2023	1	1387586000.00
14	2	2023	2	1424615000.00
15	2	2023	3	1175044000.00
16	2	2023	4	953541000.00
17	2	2024	1	2752476000.00
18	2	2024	2	927605000.00
19	2	2024	3	642675000.00
20	2	2024	4	813583000.00
21	2	2025	1	1839385000.00
22	2	2025	2	1648075000.00
23	2	2025	3	1686622000.00
24	2	2025	4	747994000.00
25	3	2023	1	301621000.00
26	3	2023	2	1268043000.00
27	3	2023	3	334340000.00
28	3	2023	4	840025000.00
29	3	2024	1	2179893000.00
30	3	2024	2	644510000.00
31	3	2024	3	1923260000.00
32	3	2024	4	1747907000.00
33	3	2025	1	901095000.00
34	3	2025	2	1670711000.00
35	3	2025	3	914407000.00
36	3	2025	4	617282000.00
37	4	2023	1	596575000.00
38	4	2023	2	1420503000.00
39	4	2023	3	2638824000.00
40	4	2023	4	720856000.00
41	4	2024	1	1346500000.00
42	4	2024	2	666561000.00
43	4	2024	3	386981000.00
44	4	2024	4	2641068000.00
45	4	2025	1	1938645000.00
46	4	2025	2	1803305000.00
47	4	2025	3	2392682000.00
48	4	2025	4	2641118000.00
49	5	2023	1	2627060000.00
50	5	2023	2	2275066000.00
51	5	2023	3	1007080000.00
52	5	2023	4	1516695000.00
53	5	2024	1	1385139000.00
54	5	2024	2	670193000.00
55	5	2024	3	248109000.00
56	5	2024	4	2891758000.00
57	5	2025	1	1887376000.00
58	5	2025	2	415733000.00
59	5	2025	3	2363942000.00
60	5	2025	4	953324000.00
61	1	2026	1	1793507000.00
62	1	2026	2	1841815000.00
63	1	2026	3	2871483000.00
64	2	2026	1	2425400000.00
65	2	2026	2	2476561000.00
66	2	2026	3	957286000.00
67	3	2026	1	794576000.00
68	3	2026	2	1504202000.00
69	3	2026	3	923356000.00
70	4	2026	1	862265000.00
71	4	2026	2	1915366000.00
72	4	2026	3	2650267000.00
73	5	2026	1	1708297000.00
74	5	2026	2	1051394000.00
75	5	2026	3	2319315000.00
\.


--
-- Data for Name: transactions; Type: TABLE DATA; Schema: texttosql; Owner: -
--

COPY texttosql.transactions (transaction_id, department_id, transaction_type, category, amount, currency, transaction_date, approved_by_employee_id) FROM stdin;
1	1	revenue	licensing	290019000.00	IDR	2025-02-07	\N
2	1	expense	marketing_spend	16027000.00	IDR	2024-05-12	27
3	1	revenue	licensing	425895000.00	IDR	2023-03-26	4
4	1	expense	office_supplies	52989000.00	IDR	2024-11-29	21
5	1	revenue	consulting_income	412054000.00	IDR	2025-07-30	12
6	1	expense	office_supplies	14256000.00	IDR	2024-07-07	21
7	1	expense	training	62016000.00	IDR	2024-07-03	27
8	1	expense	software	66492000.00	IDR	2024-05-14	15
9	1	expense	training	48904000.00	IDR	2025-10-09	1
10	1	expense	software	39106000.00	IDR	2024-11-28	9
11	1	expense	training	56154000.00	IDR	2025-11-24	1
12	1	expense	travel	19460000.00	IDR	2024-05-07	18
13	1	expense	marketing_spend	57005000.00	IDR	2023-07-10	1
14	1	expense	office_supplies	55405000.00	IDR	2025-01-25	19
15	1	expense	training	27632000.00	IDR	2024-11-08	\N
16	1	expense	office_supplies	21819000.00	IDR	2024-01-30	4
17	1	expense	marketing_spend	42962000.00	IDR	2024-01-28	6
18	1	revenue	consulting_income	141867000.00	IDR	2025-12-10	25
19	1	expense	travel	66644000.00	IDR	2024-01-03	12
20	1	expense	marketing_spend	42824000.00	IDR	2024-08-21	2
21	1	expense	software	51102000.00	IDR	2023-01-26	4
22	1	expense	office_supplies	38401000.00	IDR	2024-06-01	2
23	1	expense	office_supplies	9304000.00	IDR	2023-06-01	16
24	1	expense	marketing_spend	4478000.00	IDR	2023-11-02	\N
25	1	expense	consulting	6997000.00	IDR	2025-05-02	18
26	1	expense	training	18210000.00	IDR	2025-06-25	15
27	1	expense	training	79204000.00	IDR	2023-05-04	20
28	1	expense	marketing_spend	8119000.00	IDR	2024-03-08	21
29	1	expense	travel	12733000.00	IDR	2023-11-17	3
30	1	revenue	consulting_income	346239000.00	IDR	2024-04-19	2
31	1	expense	consulting	56298000.00	IDR	2024-04-23	22
32	1	expense	marketing_spend	47265000.00	IDR	2025-05-20	7
33	1	revenue	subscription_revenue	325579000.00	IDR	2023-10-19	\N
34	1	revenue	subscription_revenue	397351000.00	IDR	2024-08-14	27
35	1	expense	office_supplies	55157000.00	IDR	2025-10-21	9
36	1	expense	office_supplies	6619000.00	IDR	2024-10-22	14
37	1	expense	travel	7488000.00	IDR	2023-02-12	\N
38	1	expense	marketing_spend	65749000.00	IDR	2023-12-25	25
39	1	expense	marketing_spend	35490000.00	IDR	2025-06-11	19
40	1	expense	office_supplies	77531000.00	IDR	2024-11-13	14
41	1	expense	travel	68647000.00	IDR	2025-10-11	23
42	1	expense	office_supplies	65123000.00	IDR	2023-06-30	15
43	1	expense	consulting	9451000.00	IDR	2023-01-03	17
44	1	expense	training	37066000.00	IDR	2025-01-10	17
45	1	expense	office_supplies	50108000.00	IDR	2024-06-30	7
46	1	expense	consulting	35162000.00	IDR	2023-03-01	4
47	1	expense	training	63985000.00	IDR	2023-01-29	10
48	1	expense	travel	18131000.00	IDR	2025-08-03	4
49	1	expense	marketing_spend	66605000.00	IDR	2024-08-20	23
50	1	expense	consulting	33356000.00	IDR	2024-05-14	16
51	1	expense	software	30810000.00	IDR	2025-11-06	\N
52	1	expense	software	69149000.00	IDR	2025-04-29	26
53	1	expense	training	21520000.00	IDR	2024-09-03	24
54	1	expense	training	79912000.00	IDR	2025-07-03	5
55	1	expense	consulting	26729000.00	IDR	2025-07-21	13
56	1	expense	software	78466000.00	IDR	2024-04-23	13
57	1	expense	office_supplies	3683000.00	IDR	2025-08-26	\N
58	1	expense	office_supplies	31009000.00	IDR	2023-11-08	27
59	1	expense	travel	10274000.00	IDR	2024-11-10	\N
60	1	expense	office_supplies	8157000.00	IDR	2023-02-01	\N
61	1	expense	office_supplies	69700000.00	IDR	2023-06-03	\N
62	1	expense	consulting	27217000.00	IDR	2023-06-14	21
63	1	expense	marketing_spend	68776000.00	IDR	2025-09-26	11
64	1	expense	travel	49473000.00	IDR	2024-08-11	22
65	1	expense	marketing_spend	7412000.00	IDR	2023-07-25	\N
66	1	expense	marketing_spend	24097000.00	IDR	2023-04-25	11
67	1	expense	consulting	34569000.00	IDR	2024-01-04	14
68	1	revenue	client_payment	306698000.00	IDR	2024-05-08	22
69	1	expense	training	11621000.00	IDR	2025-07-30	9
70	1	expense	travel	71933000.00	IDR	2023-11-20	10
71	1	revenue	licensing	493888000.00	IDR	2024-05-27	14
72	1	expense	consulting	16098000.00	IDR	2023-08-07	16
73	1	revenue	licensing	289532000.00	IDR	2024-08-27	\N
74	1	revenue	consulting_income	140868000.00	IDR	2023-04-11	22
75	1	expense	marketing_spend	39839000.00	IDR	2024-08-09	\N
76	1	expense	software	48644000.00	IDR	2024-01-25	21
77	1	expense	marketing_spend	60495000.00	IDR	2023-10-08	22
78	1	expense	marketing_spend	51778000.00	IDR	2023-03-10	15
79	1	expense	marketing_spend	10687000.00	IDR	2024-10-31	\N
80	1	expense	software	16223000.00	IDR	2025-12-23	12
81	1	expense	consulting	66472000.00	IDR	2025-09-13	27
82	1	expense	consulting	59775000.00	IDR	2025-08-17	4
83	1	expense	software	60381000.00	IDR	2025-03-24	22
84	1	expense	training	29389000.00	IDR	2024-06-25	1
85	1	expense	office_supplies	29613000.00	IDR	2025-02-19	9
86	1	expense	consulting	8846000.00	IDR	2024-11-02	1
87	1	expense	software	51883000.00	IDR	2024-09-10	15
88	1	expense	travel	11354000.00	IDR	2024-09-15	\N
89	1	expense	travel	7956000.00	IDR	2023-10-05	\N
90	1	expense	consulting	53705000.00	IDR	2025-05-08	18
91	1	expense	marketing_spend	12531000.00	IDR	2025-09-29	4
92	1	expense	consulting	2811000.00	IDR	2025-01-28	\N
93	1	revenue	consulting_income	475525000.00	IDR	2023-07-23	\N
94	1	expense	consulting	43648000.00	IDR	2025-01-04	\N
95	1	revenue	licensing	98955000.00	IDR	2025-07-20	27
96	1	revenue	subscription_revenue	322644000.00	IDR	2023-04-14	1
97	1	expense	software	79108000.00	IDR	2023-05-21	7
98	1	expense	training	16731000.00	IDR	2024-11-03	8
99	1	expense	training	426000.00	IDR	2023-10-24	\N
100	1	expense	training	20202000.00	IDR	2023-02-22	22
101	1	revenue	licensing	396042000.00	IDR	2023-02-02	11
102	1	revenue	client_payment	67745000.00	IDR	2023-05-11	4
103	1	expense	consulting	41156000.00	IDR	2024-03-29	17
104	1	expense	travel	58234000.00	IDR	2025-12-03	\N
105	1	expense	marketing_spend	77129000.00	IDR	2025-04-02	16
106	1	expense	travel	39323000.00	IDR	2023-05-31	\N
107	1	expense	consulting	48742000.00	IDR	2024-10-27	9
108	1	expense	training	42538000.00	IDR	2025-05-31	20
109	1	revenue	client_payment	427132000.00	IDR	2024-03-16	25
110	1	expense	software	33222000.00	IDR	2025-05-01	13
111	1	expense	consulting	34256000.00	IDR	2023-11-09	12
112	1	expense	office_supplies	5557000.00	IDR	2025-06-03	3
113	1	revenue	licensing	406826000.00	IDR	2024-11-06	19
114	1	expense	office_supplies	28417000.00	IDR	2025-05-16	25
115	1	expense	marketing_spend	4305000.00	IDR	2024-08-12	\N
116	1	expense	consulting	8467000.00	IDR	2025-09-14	5
117	1	revenue	client_payment	178306000.00	IDR	2024-07-24	4
118	1	expense	office_supplies	67643000.00	IDR	2023-02-23	\N
119	1	expense	marketing_spend	66391000.00	IDR	2024-07-13	6
120	1	expense	consulting	73739000.00	IDR	2023-10-21	6
121	1	expense	office_supplies	5753000.00	IDR	2023-07-07	1
122	1	expense	software	30220000.00	IDR	2025-01-27	6
123	1	expense	consulting	62191000.00	IDR	2023-04-18	3
124	1	revenue	client_payment	338615000.00	IDR	2025-05-18	22
125	1	expense	office_supplies	33252000.00	IDR	2023-08-22	17
126	1	expense	travel	22803000.00	IDR	2025-12-15	16
127	1	expense	travel	17797000.00	IDR	2023-04-23	\N
128	1	revenue	licensing	472935000.00	IDR	2024-06-07	25
129	1	expense	travel	817000.00	IDR	2025-05-31	\N
130	1	revenue	consulting_income	268628000.00	IDR	2024-12-26	18
131	1	revenue	client_payment	220929000.00	IDR	2024-10-03	3
132	1	expense	training	32473000.00	IDR	2023-08-24	10
133	1	expense	consulting	13915000.00	IDR	2025-07-31	\N
134	1	expense	consulting	7233000.00	IDR	2025-06-11	8
135	1	expense	training	6476000.00	IDR	2024-11-26	\N
136	1	revenue	subscription_revenue	42808000.00	IDR	2025-11-10	17
137	1	revenue	licensing	178794000.00	IDR	2023-10-30	\N
138	1	revenue	subscription_revenue	131704000.00	IDR	2023-06-04	5
139	1	revenue	consulting_income	234657000.00	IDR	2025-07-08	19
140	1	expense	training	51511000.00	IDR	2024-10-23	\N
141	1	expense	marketing_spend	25428000.00	IDR	2025-06-24	16
142	1	expense	consulting	47395000.00	IDR	2024-09-27	3
143	1	expense	travel	4740000.00	IDR	2024-08-10	\N
144	1	revenue	client_payment	309429000.00	IDR	2023-03-26	15
145	1	expense	training	52217000.00	IDR	2025-10-23	16
146	1	revenue	client_payment	228009000.00	IDR	2024-12-04	27
147	1	expense	travel	40463000.00	IDR	2025-06-15	8
148	1	expense	training	41915000.00	IDR	2024-08-02	12
149	1	expense	consulting	54376000.00	IDR	2024-11-16	21
150	1	revenue	client_payment	281192000.00	IDR	2023-11-04	9
151	1	expense	training	53156000.00	IDR	2024-09-27	\N
152	1	expense	marketing_spend	53038000.00	IDR	2023-06-23	23
153	1	expense	office_supplies	51551000.00	IDR	2025-12-14	5
154	1	revenue	consulting_income	256702000.00	IDR	2024-01-05	10
155	1	expense	consulting	75824000.00	IDR	2023-10-09	8
156	1	revenue	licensing	422992000.00	IDR	2025-12-14	25
157	1	revenue	licensing	438814000.00	IDR	2025-02-10	20
158	1	revenue	subscription_revenue	416516000.00	IDR	2023-12-06	26
159	1	expense	travel	32987000.00	IDR	2025-06-28	8
160	1	expense	marketing_spend	62747000.00	IDR	2024-09-25	8
161	1	expense	office_supplies	72337000.00	IDR	2025-06-21	22
162	1	expense	consulting	62294000.00	IDR	2023-11-28	14
163	1	expense	training	11244000.00	IDR	2025-09-11	21
164	1	expense	training	74757000.00	IDR	2023-09-13	17
165	1	expense	software	21969000.00	IDR	2023-10-29	\N
166	1	expense	travel	75724000.00	IDR	2024-12-16	15
167	1	expense	office_supplies	4450000.00	IDR	2025-10-25	\N
168	1	expense	office_supplies	79563000.00	IDR	2024-10-14	1
169	1	expense	marketing_spend	52067000.00	IDR	2023-03-20	5
170	1	expense	office_supplies	55747000.00	IDR	2025-08-18	23
171	1	expense	travel	72487000.00	IDR	2023-11-03	7
172	1	expense	marketing_spend	48789000.00	IDR	2024-08-13	25
173	1	revenue	client_payment	28636000.00	IDR	2025-07-25	26
174	1	revenue	consulting_income	300386000.00	IDR	2024-05-10	17
175	1	expense	consulting	34453000.00	IDR	2025-05-03	8
176	1	revenue	client_payment	264125000.00	IDR	2025-11-05	17
177	1	expense	training	44421000.00	IDR	2023-03-31	16
178	1	expense	consulting	20441000.00	IDR	2023-05-19	26
179	1	expense	marketing_spend	52637000.00	IDR	2024-11-11	19
180	1	revenue	licensing	275277000.00	IDR	2025-08-09	6
181	1	expense	office_supplies	50613000.00	IDR	2025-07-26	3
182	1	revenue	subscription_revenue	26684000.00	IDR	2024-10-08	2
183	1	expense	training	31978000.00	IDR	2024-06-02	16
184	1	revenue	subscription_revenue	146625000.00	IDR	2023-04-08	\N
185	1	expense	consulting	22003000.00	IDR	2025-03-30	14
186	1	expense	office_supplies	27255000.00	IDR	2025-10-15	23
187	1	expense	training	21484000.00	IDR	2023-06-11	14
188	1	expense	software	43729000.00	IDR	2024-11-02	3
189	1	expense	consulting	35784000.00	IDR	2025-06-28	6
190	1	expense	travel	58200000.00	IDR	2025-06-09	\N
191	1	expense	travel	6188000.00	IDR	2025-11-16	12
192	1	expense	marketing_spend	12967000.00	IDR	2025-06-16	20
193	1	revenue	client_payment	121818000.00	IDR	2025-02-23	12
194	1	expense	travel	48487000.00	IDR	2025-01-31	12
195	1	expense	travel	45999000.00	IDR	2024-10-05	13
196	1	expense	software	76850000.00	IDR	2025-10-19	6
197	1	expense	training	9597000.00	IDR	2025-07-02	23
198	1	revenue	licensing	348520000.00	IDR	2024-02-14	\N
199	1	revenue	client_payment	228761000.00	IDR	2025-06-30	\N
200	1	expense	marketing_spend	77411000.00	IDR	2024-12-12	\N
201	1	expense	training	43465000.00	IDR	2023-11-19	\N
202	1	expense	marketing_spend	51088000.00	IDR	2024-04-04	17
203	1	revenue	subscription_revenue	397073000.00	IDR	2023-02-23	16
204	1	expense	training	29639000.00	IDR	2023-09-23	18
205	1	expense	travel	5447000.00	IDR	2025-09-07	23
206	1	expense	office_supplies	65902000.00	IDR	2023-06-01	11
207	1	expense	marketing_spend	41485000.00	IDR	2024-01-08	27
208	1	expense	software	34723000.00	IDR	2023-04-24	\N
209	1	expense	training	12411000.00	IDR	2024-04-06	11
210	1	expense	training	71615000.00	IDR	2024-02-07	9
211	1	expense	training	22101000.00	IDR	2025-12-28	20
212	1	revenue	subscription_revenue	297945000.00	IDR	2024-11-22	6
213	1	expense	training	3487000.00	IDR	2023-02-28	\N
214	1	revenue	licensing	327309000.00	IDR	2023-03-04	14
215	1	expense	marketing_spend	43737000.00	IDR	2025-09-16	10
216	1	revenue	consulting_income	152230000.00	IDR	2023-11-20	2
217	1	expense	office_supplies	37262000.00	IDR	2024-10-02	5
218	1	expense	consulting	58789000.00	IDR	2025-03-27	\N
219	1	revenue	licensing	259915000.00	IDR	2025-08-13	8
220	1	revenue	consulting_income	127720000.00	IDR	2025-02-25	10
221	1	expense	office_supplies	20012000.00	IDR	2023-11-24	\N
222	1	expense	training	57746000.00	IDR	2025-10-17	6
223	1	expense	office_supplies	40001000.00	IDR	2023-07-04	1
224	1	expense	training	36687000.00	IDR	2024-12-23	19
225	1	revenue	licensing	249973000.00	IDR	2025-08-21	\N
226	1	expense	travel	67804000.00	IDR	2025-01-19	9
227	1	expense	consulting	3810000.00	IDR	2023-04-15	\N
228	1	expense	software	29129000.00	IDR	2025-10-29	13
229	1	expense	training	22522000.00	IDR	2023-09-01	\N
230	1	revenue	client_payment	199982000.00	IDR	2025-01-18	11
231	1	expense	software	48277000.00	IDR	2023-04-03	2
232	1	revenue	licensing	402963000.00	IDR	2025-11-21	5
233	1	revenue	licensing	85439000.00	IDR	2024-09-04	\N
234	1	expense	training	66297000.00	IDR	2024-09-05	23
235	1	expense	travel	29595000.00	IDR	2024-09-22	14
236	1	expense	marketing_spend	69794000.00	IDR	2025-08-29	20
237	1	expense	marketing_spend	62676000.00	IDR	2024-04-11	19
238	1	expense	training	38540000.00	IDR	2025-02-17	24
239	1	revenue	subscription_revenue	20627000.00	IDR	2023-08-14	\N
240	1	revenue	consulting_income	160278000.00	IDR	2024-02-22	23
241	1	expense	training	73658000.00	IDR	2023-05-08	\N
242	1	expense	training	16746000.00	IDR	2025-09-06	22
243	1	expense	consulting	76544000.00	IDR	2024-12-02	18
244	1	expense	marketing_spend	61805000.00	IDR	2024-06-25	21
245	1	expense	software	76596000.00	IDR	2024-04-05	10
246	1	expense	consulting	61740000.00	IDR	2025-09-28	23
247	1	expense	consulting	44927000.00	IDR	2024-07-14	\N
248	1	expense	training	54194000.00	IDR	2024-12-07	13
249	1	expense	software	23378000.00	IDR	2023-06-11	23
250	1	expense	office_supplies	52547000.00	IDR	2024-02-18	7
251	1	expense	consulting	74655000.00	IDR	2023-08-12	5
252	1	expense	training	19295000.00	IDR	2024-04-07	17
253	1	expense	travel	8196000.00	IDR	2023-07-25	16
254	1	expense	software	613000.00	IDR	2023-11-20	\N
255	1	expense	office_supplies	38300000.00	IDR	2024-10-19	10
256	1	expense	travel	72653000.00	IDR	2024-04-20	19
257	1	expense	marketing_spend	68057000.00	IDR	2025-05-05	6
258	1	expense	software	74727000.00	IDR	2025-03-24	27
259	1	expense	software	74941000.00	IDR	2024-08-15	\N
260	1	expense	travel	24012000.00	IDR	2024-08-05	11
261	1	expense	marketing_spend	43555000.00	IDR	2025-10-29	5
262	1	expense	software	64743000.00	IDR	2025-07-28	24
263	1	expense	marketing_spend	15059000.00	IDR	2024-08-27	26
264	1	expense	software	14204000.00	IDR	2025-04-10	\N
265	1	expense	training	26369000.00	IDR	2024-01-14	4
266	1	expense	office_supplies	26023000.00	IDR	2025-02-24	9
267	1	revenue	licensing	477247000.00	IDR	2023-01-24	24
268	1	expense	consulting	55483000.00	IDR	2025-08-11	4
269	1	expense	office_supplies	54949000.00	IDR	2024-09-28	\N
270	1	expense	marketing_spend	73307000.00	IDR	2024-03-28	20
271	1	revenue	subscription_revenue	241700000.00	IDR	2025-02-04	20
272	1	expense	training	73041000.00	IDR	2024-03-23	26
273	1	expense	marketing_spend	60428000.00	IDR	2023-06-17	\N
274	1	expense	training	56361000.00	IDR	2023-08-18	19
275	1	revenue	subscription_revenue	288487000.00	IDR	2025-12-01	11
276	1	expense	marketing_spend	16591000.00	IDR	2025-11-11	3
277	1	expense	travel	36384000.00	IDR	2023-04-29	15
278	1	expense	marketing_spend	64592000.00	IDR	2024-06-05	13
279	1	expense	marketing_spend	17589000.00	IDR	2024-12-06	14
280	1	expense	training	79531000.00	IDR	2023-05-22	\N
281	1	expense	office_supplies	2732000.00	IDR	2025-04-17	\N
282	1	revenue	subscription_revenue	384085000.00	IDR	2025-05-10	\N
283	1	expense	office_supplies	35993000.00	IDR	2025-02-12	\N
284	1	expense	marketing_spend	77139000.00	IDR	2023-09-30	\N
285	1	expense	consulting	9667000.00	IDR	2025-03-15	\N
286	1	expense	marketing_spend	78302000.00	IDR	2023-02-16	25
287	1	expense	office_supplies	53945000.00	IDR	2025-02-15	18
288	1	expense	software	36958000.00	IDR	2023-08-20	7
289	1	revenue	consulting_income	309387000.00	IDR	2023-02-02	\N
290	1	revenue	client_payment	54944000.00	IDR	2023-04-10	20
291	1	revenue	client_payment	204121000.00	IDR	2023-04-26	7
292	1	revenue	licensing	120910000.00	IDR	2024-10-15	\N
293	1	expense	marketing_spend	65507000.00	IDR	2025-12-03	5
294	1	revenue	licensing	141201000.00	IDR	2023-12-25	19
295	1	expense	office_supplies	44557000.00	IDR	2025-02-19	12
296	1	expense	consulting	55765000.00	IDR	2025-02-09	10
297	1	revenue	consulting_income	124279000.00	IDR	2023-10-23	23
298	1	expense	travel	45078000.00	IDR	2025-12-21	\N
299	1	revenue	subscription_revenue	131223000.00	IDR	2025-07-10	3
300	1	expense	travel	42944000.00	IDR	2024-07-03	2
301	1	expense	training	48313000.00	IDR	2024-01-21	\N
302	1	expense	training	58000000.00	IDR	2024-03-03	16
303	1	expense	consulting	24394000.00	IDR	2024-03-09	\N
304	1	expense	marketing_spend	9562000.00	IDR	2025-09-07	\N
305	1	expense	marketing_spend	48431000.00	IDR	2024-10-20	8
306	1	expense	office_supplies	37407000.00	IDR	2024-06-19	10
307	1	expense	office_supplies	37387000.00	IDR	2025-08-19	24
308	1	expense	consulting	73164000.00	IDR	2023-04-04	14
309	1	expense	software	59352000.00	IDR	2025-05-05	18
310	1	expense	software	26523000.00	IDR	2024-05-18	27
311	1	expense	marketing_spend	75488000.00	IDR	2025-09-27	25
312	1	expense	marketing_spend	59220000.00	IDR	2024-12-22	24
313	1	revenue	consulting_income	96104000.00	IDR	2023-05-01	\N
314	1	expense	travel	75626000.00	IDR	2023-01-14	25
315	1	expense	marketing_spend	18668000.00	IDR	2024-03-23	1
316	1	expense	consulting	5024000.00	IDR	2025-09-16	20
317	1	expense	travel	728000.00	IDR	2025-04-22	\N
318	1	revenue	licensing	270190000.00	IDR	2025-05-31	17
319	1	expense	software	8740000.00	IDR	2024-05-08	5
320	1	revenue	licensing	408531000.00	IDR	2023-06-11	13
321	1	expense	office_supplies	36828000.00	IDR	2024-04-07	23
322	1	expense	travel	52368000.00	IDR	2023-03-06	\N
323	1	revenue	consulting_income	191699000.00	IDR	2023-01-20	21
324	1	expense	travel	40089000.00	IDR	2024-11-09	26
325	1	expense	travel	71604000.00	IDR	2024-04-15	\N
326	1	revenue	consulting_income	139192000.00	IDR	2024-07-28	\N
327	1	expense	training	52717000.00	IDR	2023-02-02	11
328	1	expense	training	11706000.00	IDR	2025-03-26	27
329	1	expense	consulting	13164000.00	IDR	2025-03-07	27
330	1	expense	training	26672000.00	IDR	2023-06-10	5
331	1	expense	consulting	4485000.00	IDR	2025-06-14	\N
332	1	revenue	client_payment	173593000.00	IDR	2025-03-23	20
333	1	expense	consulting	2564000.00	IDR	2024-07-13	\N
334	1	expense	office_supplies	39350000.00	IDR	2025-06-03	13
335	1	revenue	consulting_income	47419000.00	IDR	2024-05-19	26
336	1	expense	travel	21584000.00	IDR	2023-11-12	26
337	1	expense	consulting	28984000.00	IDR	2025-06-29	10
338	1	expense	consulting	8358000.00	IDR	2025-07-08	14
339	1	expense	training	32762000.00	IDR	2023-07-10	12
340	1	expense	consulting	69125000.00	IDR	2025-03-05	14
341	1	expense	marketing_spend	72111000.00	IDR	2024-05-12	\N
342	1	expense	software	54888000.00	IDR	2024-09-08	9
343	1	expense	software	5249000.00	IDR	2024-09-05	14
344	1	expense	travel	29018000.00	IDR	2025-10-12	\N
345	1	expense	software	36737000.00	IDR	2025-03-21	1
346	1	expense	training	30515000.00	IDR	2025-06-20	\N
347	1	expense	marketing_spend	77943000.00	IDR	2024-02-16	11
348	1	expense	software	77173000.00	IDR	2024-08-19	\N
349	1	expense	marketing_spend	39382000.00	IDR	2024-10-29	8
350	1	expense	office_supplies	29328000.00	IDR	2024-02-14	\N
351	1	expense	training	14558000.00	IDR	2025-08-03	1
352	1	expense	software	35189000.00	IDR	2023-05-22	23
353	1	expense	office_supplies	53904000.00	IDR	2024-05-10	10
354	1	expense	software	57276000.00	IDR	2025-07-08	3
355	1	expense	office_supplies	46663000.00	IDR	2025-05-06	23
356	1	expense	consulting	56190000.00	IDR	2023-06-24	20
357	1	revenue	subscription_revenue	330513000.00	IDR	2023-04-01	21
358	1	expense	marketing_spend	54262000.00	IDR	2024-11-10	25
359	1	expense	office_supplies	8654000.00	IDR	2025-11-11	8
360	1	expense	training	46525000.00	IDR	2025-02-05	15
361	1	expense	marketing_spend	47169000.00	IDR	2023-02-20	12
362	1	expense	consulting	33395000.00	IDR	2023-08-26	\N
363	1	expense	marketing_spend	11506000.00	IDR	2024-02-28	15
364	1	expense	consulting	38198000.00	IDR	2025-07-15	23
365	1	expense	consulting	3766000.00	IDR	2023-08-24	\N
366	1	revenue	licensing	325745000.00	IDR	2024-05-14	6
367	1	expense	training	12979000.00	IDR	2024-04-19	15
368	1	expense	marketing_spend	14919000.00	IDR	2025-03-21	14
369	1	revenue	subscription_revenue	227540000.00	IDR	2024-03-15	1
370	1	revenue	client_payment	290787000.00	IDR	2024-01-18	18
371	1	expense	software	36713000.00	IDR	2025-12-16	16
372	1	expense	consulting	47838000.00	IDR	2023-08-22	19
373	1	expense	office_supplies	49466000.00	IDR	2024-09-01	23
374	1	expense	training	6963000.00	IDR	2024-05-03	4
375	1	expense	software	29990000.00	IDR	2025-05-06	13
376	1	expense	training	30820000.00	IDR	2023-12-21	21
377	1	expense	office_supplies	23249000.00	IDR	2025-07-12	27
378	1	expense	consulting	76157000.00	IDR	2025-02-25	7
379	1	expense	training	52315000.00	IDR	2025-05-01	16
380	1	expense	office_supplies	39198000.00	IDR	2024-03-27	1
381	1	expense	consulting	18143000.00	IDR	2025-07-25	25
382	1	expense	office_supplies	44068000.00	IDR	2024-07-02	4
383	1	expense	consulting	43455000.00	IDR	2025-06-22	25
384	1	expense	office_supplies	8373000.00	IDR	2024-05-21	25
385	1	expense	travel	36089000.00	IDR	2023-06-28	27
386	1	expense	travel	62095000.00	IDR	2024-12-19	26
387	1	expense	training	50695000.00	IDR	2024-02-28	5
388	1	expense	travel	45692000.00	IDR	2023-12-11	20
389	1	expense	marketing_spend	23552000.00	IDR	2023-07-15	17
390	1	revenue	consulting_income	459791000.00	IDR	2023-09-17	\N
391	1	expense	software	20124000.00	IDR	2024-05-21	27
392	1	expense	marketing_spend	31538000.00	IDR	2024-07-04	21
393	1	expense	office_supplies	36269000.00	IDR	2023-07-10	25
394	1	expense	marketing_spend	22402000.00	IDR	2025-01-25	\N
395	1	expense	office_supplies	26318000.00	IDR	2023-07-10	25
396	1	expense	office_supplies	50860000.00	IDR	2025-12-30	3
397	1	expense	office_supplies	66023000.00	IDR	2024-08-03	11
398	1	expense	training	10621000.00	IDR	2024-12-04	\N
399	1	expense	travel	3866000.00	IDR	2025-07-30	\N
400	1	revenue	subscription_revenue	223437000.00	IDR	2024-02-19	14
401	1	expense	software	70595000.00	IDR	2023-07-11	9
402	1	expense	consulting	6777000.00	IDR	2023-12-05	21
403	1	revenue	licensing	364364000.00	IDR	2023-07-06	14
404	1	expense	travel	17231000.00	IDR	2024-04-08	19
405	1	expense	office_supplies	941000.00	IDR	2024-12-04	\N
406	1	expense	office_supplies	55584000.00	IDR	2025-02-23	8
407	1	revenue	client_payment	56085000.00	IDR	2023-10-08	10
408	1	expense	software	51398000.00	IDR	2025-12-22	3
409	1	expense	training	52072000.00	IDR	2024-03-12	24
410	1	expense	software	73608000.00	IDR	2024-03-20	15
411	1	revenue	client_payment	74307000.00	IDR	2025-02-25	24
412	1	expense	office_supplies	25297000.00	IDR	2023-06-22	9
413	1	revenue	licensing	390590000.00	IDR	2024-09-09	22
414	1	revenue	subscription_revenue	375183000.00	IDR	2024-05-05	2
622	2	expense	software	3387000.00	IDR	2024-10-22	\N
415	1	expense	travel	19438000.00	IDR	2025-12-17	3
416	1	expense	travel	78953000.00	IDR	2023-09-28	\N
417	1	expense	training	33785000.00	IDR	2025-08-22	6
418	1	expense	travel	1532000.00	IDR	2023-05-19	\N
419	1	revenue	subscription_revenue	24714000.00	IDR	2025-03-26	26
420	1	expense	marketing_spend	57068000.00	IDR	2025-04-03	14
421	1	revenue	subscription_revenue	142347000.00	IDR	2024-02-21	17
422	1	expense	software	43004000.00	IDR	2023-05-16	21
423	1	expense	office_supplies	58451000.00	IDR	2024-05-15	2
424	1	revenue	consulting_income	62413000.00	IDR	2024-09-25	2
425	1	expense	marketing_spend	59305000.00	IDR	2023-10-09	23
426	1	expense	software	39814000.00	IDR	2024-06-14	17
427	1	revenue	subscription_revenue	376139000.00	IDR	2023-08-30	\N
428	1	expense	travel	26934000.00	IDR	2023-05-11	17
429	1	expense	training	50277000.00	IDR	2025-01-07	17
430	1	revenue	subscription_revenue	187005000.00	IDR	2023-08-25	4
431	1	revenue	client_payment	26799000.00	IDR	2024-05-15	\N
432	1	revenue	licensing	194575000.00	IDR	2025-05-08	2
433	1	revenue	subscription_revenue	211047000.00	IDR	2023-06-09	9
434	1	expense	travel	40263000.00	IDR	2024-01-03	\N
435	1	revenue	client_payment	477269000.00	IDR	2024-08-01	15
436	1	expense	consulting	26319000.00	IDR	2025-01-25	1
437	1	revenue	licensing	371090000.00	IDR	2025-10-07	12
438	1	expense	software	58651000.00	IDR	2024-05-17	26
439	1	revenue	consulting_income	16836000.00	IDR	2023-01-20	21
440	1	expense	travel	60763000.00	IDR	2024-09-21	24
441	1	revenue	subscription_revenue	212809000.00	IDR	2023-10-19	\N
442	1	expense	travel	3703000.00	IDR	2024-04-19	\N
443	1	expense	training	33162000.00	IDR	2025-07-27	\N
444	1	expense	travel	46545000.00	IDR	2025-03-18	21
445	1	revenue	client_payment	220317000.00	IDR	2024-04-29	\N
446	1	expense	consulting	74098000.00	IDR	2024-10-30	27
447	1	expense	consulting	18842000.00	IDR	2023-10-06	\N
448	1	expense	training	8896000.00	IDR	2025-08-12	15
449	1	expense	travel	42967000.00	IDR	2024-03-01	\N
450	1	expense	office_supplies	21348000.00	IDR	2024-09-15	6
451	1	expense	marketing_spend	48344000.00	IDR	2023-10-31	11
452	1	revenue	subscription_revenue	484358000.00	IDR	2024-09-04	2
453	1	expense	software	2680000.00	IDR	2025-04-08	\N
454	1	expense	training	59897000.00	IDR	2023-07-28	15
455	1	expense	software	9892000.00	IDR	2024-03-31	25
456	1	revenue	consulting_income	189259000.00	IDR	2023-06-22	21
457	1	expense	consulting	73411000.00	IDR	2024-02-09	3
458	1	expense	office_supplies	64782000.00	IDR	2024-11-10	27
459	1	revenue	consulting_income	30066000.00	IDR	2025-06-06	\N
460	1	expense	office_supplies	39791000.00	IDR	2023-12-20	14
461	1	expense	software	22144000.00	IDR	2023-03-12	5
462	1	expense	training	19814000.00	IDR	2025-09-08	14
463	1	revenue	licensing	194593000.00	IDR	2025-12-12	21
464	1	revenue	client_payment	494755000.00	IDR	2025-09-09	12
465	1	expense	office_supplies	27654000.00	IDR	2025-03-06	11
466	1	expense	travel	25646000.00	IDR	2024-07-29	26
467	1	revenue	consulting_income	267069000.00	IDR	2023-11-23	8
468	1	revenue	subscription_revenue	136931000.00	IDR	2023-04-25	24
469	1	expense	software	46140000.00	IDR	2025-03-06	\N
470	1	expense	software	14253000.00	IDR	2025-01-04	26
471	1	expense	travel	56336000.00	IDR	2023-10-19	19
472	1	expense	software	66968000.00	IDR	2024-09-24	16
473	1	revenue	client_payment	49677000.00	IDR	2023-02-10	8
474	1	expense	travel	26672000.00	IDR	2023-09-25	26
475	1	expense	software	73519000.00	IDR	2023-05-02	11
476	1	revenue	subscription_revenue	388311000.00	IDR	2023-05-29	12
477	1	expense	marketing_spend	31769000.00	IDR	2024-10-22	10
478	1	revenue	subscription_revenue	367514000.00	IDR	2025-09-24	21
479	1	expense	software	56633000.00	IDR	2024-12-31	20
480	1	revenue	subscription_revenue	192300000.00	IDR	2023-09-18	10
481	1	revenue	client_payment	474650000.00	IDR	2025-03-12	\N
482	1	expense	training	2784000.00	IDR	2024-10-13	\N
483	1	expense	training	17827000.00	IDR	2023-10-16	16
484	1	expense	travel	19192000.00	IDR	2023-12-10	\N
485	1	expense	travel	65769000.00	IDR	2024-11-18	24
486	1	expense	consulting	16933000.00	IDR	2024-06-09	12
487	1	expense	marketing_spend	302000.00	IDR	2025-03-01	\N
488	1	expense	office_supplies	77534000.00	IDR	2025-10-06	\N
489	1	expense	consulting	43773000.00	IDR	2024-04-06	16
490	1	revenue	client_payment	400601000.00	IDR	2024-10-14	1
491	1	expense	travel	6121000.00	IDR	2023-11-26	13
492	1	expense	training	75358000.00	IDR	2024-11-23	\N
493	1	expense	training	71479000.00	IDR	2023-12-04	14
494	1	expense	office_supplies	12737000.00	IDR	2024-01-25	7
495	1	expense	training	57819000.00	IDR	2024-07-30	9
496	1	expense	travel	4161000.00	IDR	2025-10-02	\N
497	1	revenue	licensing	6889000.00	IDR	2025-09-10	27
498	1	revenue	client_payment	107442000.00	IDR	2025-08-27	3
499	1	expense	consulting	62833000.00	IDR	2024-06-26	22
500	1	revenue	consulting_income	96516000.00	IDR	2025-01-26	\N
501	1	revenue	client_payment	135332000.00	IDR	2024-07-04	8
502	1	expense	software	60228000.00	IDR	2024-12-05	3
503	1	expense	office_supplies	77662000.00	IDR	2023-05-05	18
504	1	expense	training	33607000.00	IDR	2024-04-27	16
505	1	expense	travel	31705000.00	IDR	2023-03-13	\N
506	1	expense	training	64076000.00	IDR	2023-10-29	20
507	1	revenue	consulting_income	90575000.00	IDR	2024-03-09	\N
508	1	expense	software	3606000.00	IDR	2023-06-10	\N
509	1	expense	office_supplies	16313000.00	IDR	2024-06-12	5
510	1	expense	marketing_spend	73151000.00	IDR	2025-03-24	13
511	1	expense	consulting	41671000.00	IDR	2023-01-26	\N
512	1	expense	training	47089000.00	IDR	2025-04-28	4
513	1	revenue	client_payment	462839000.00	IDR	2024-08-08	4
514	1	expense	consulting	70256000.00	IDR	2025-09-21	21
515	1	expense	office_supplies	3190000.00	IDR	2024-07-18	\N
516	1	expense	training	48771000.00	IDR	2025-03-21	2
517	1	expense	consulting	55303000.00	IDR	2024-07-04	16
518	1	expense	travel	27162000.00	IDR	2024-07-28	10
519	1	expense	marketing_spend	54851000.00	IDR	2024-04-11	\N
520	1	revenue	consulting_income	388145000.00	IDR	2025-05-03	24
521	1	expense	travel	15197000.00	IDR	2025-04-13	27
522	1	expense	training	69402000.00	IDR	2023-11-22	17
523	1	revenue	consulting_income	72147000.00	IDR	2023-03-01	\N
524	1	revenue	subscription_revenue	419303000.00	IDR	2023-04-14	15
525	1	expense	marketing_spend	16089000.00	IDR	2025-10-31	15
526	1	expense	travel	54558000.00	IDR	2025-07-02	16
527	1	revenue	consulting_income	295506000.00	IDR	2024-06-13	6
528	1	expense	marketing_spend	7413000.00	IDR	2023-11-30	2
529	1	expense	software	68597000.00	IDR	2024-02-28	22
530	1	expense	office_supplies	41160000.00	IDR	2023-01-19	\N
531	1	expense	software	51860000.00	IDR	2024-04-03	1
532	1	expense	consulting	57077000.00	IDR	2025-05-17	9
533	1	expense	consulting	36828000.00	IDR	2025-12-02	10
534	1	expense	office_supplies	46842000.00	IDR	2025-02-05	22
535	1	expense	training	48802000.00	IDR	2025-09-13	4
536	1	revenue	licensing	322094000.00	IDR	2024-06-18	\N
537	1	expense	marketing_spend	24044000.00	IDR	2024-05-07	25
538	1	expense	training	32447000.00	IDR	2023-02-22	5
539	1	expense	consulting	20902000.00	IDR	2023-03-14	13
540	1	expense	training	65318000.00	IDR	2024-03-31	23
541	1	expense	marketing_spend	62835000.00	IDR	2025-01-04	\N
542	1	expense	software	67283000.00	IDR	2024-01-06	\N
543	1	expense	office_supplies	10410000.00	IDR	2024-01-10	26
544	1	expense	consulting	52424000.00	IDR	2024-09-20	8
545	1	expense	consulting	29860000.00	IDR	2023-08-30	15
546	1	expense	marketing_spend	46769000.00	IDR	2023-05-26	\N
547	1	expense	software	40138000.00	IDR	2025-02-20	\N
548	1	expense	office_supplies	4514000.00	IDR	2023-11-05	\N
549	2	expense	consulting	32854000.00	IDR	2023-10-21	42
550	2	expense	marketing_spend	14592000.00	IDR	2023-12-29	38
551	2	expense	travel	576000.00	IDR	2024-07-14	\N
552	2	revenue	subscription_revenue	290258000.00	IDR	2023-09-23	30
553	2	expense	marketing_spend	34467000.00	IDR	2025-02-24	43
554	2	revenue	subscription_revenue	366676000.00	IDR	2024-10-21	\N
555	2	expense	training	15408000.00	IDR	2024-04-08	35
556	2	expense	consulting	25105000.00	IDR	2024-09-18	44
557	2	revenue	client_payment	152610000.00	IDR	2025-12-09	44
558	2	expense	marketing_spend	79639000.00	IDR	2025-01-05	43
559	2	expense	software	75857000.00	IDR	2025-04-06	\N
560	2	revenue	subscription_revenue	364949000.00	IDR	2025-10-30	28
561	2	revenue	licensing	356999000.00	IDR	2024-06-07	40
562	2	expense	training	4077000.00	IDR	2023-04-09	\N
563	2	expense	marketing_spend	66922000.00	IDR	2025-05-03	31
564	2	expense	travel	43873000.00	IDR	2024-02-25	32
565	2	expense	marketing_spend	943000.00	IDR	2025-05-11	\N
566	2	expense	marketing_spend	41721000.00	IDR	2025-05-07	32
567	2	expense	travel	41024000.00	IDR	2023-08-22	37
568	2	expense	office_supplies	16052000.00	IDR	2025-12-07	36
569	2	expense	consulting	56334000.00	IDR	2025-10-13	29
570	2	expense	marketing_spend	74663000.00	IDR	2023-01-27	28
571	2	expense	travel	66852000.00	IDR	2023-07-04	32
572	2	expense	travel	57940000.00	IDR	2024-04-18	36
573	2	expense	consulting	21277000.00	IDR	2023-03-22	33
574	2	expense	consulting	64167000.00	IDR	2023-07-14	31
575	2	expense	travel	972000.00	IDR	2023-10-11	\N
576	2	expense	software	26427000.00	IDR	2024-07-03	\N
577	2	expense	travel	29935000.00	IDR	2025-03-31	31
578	2	expense	office_supplies	21892000.00	IDR	2025-05-13	43
579	2	expense	software	9222000.00	IDR	2023-11-23	29
580	2	revenue	consulting_income	402121000.00	IDR	2025-02-16	33
581	2	expense	training	2500000.00	IDR	2023-09-25	\N
582	2	expense	office_supplies	9212000.00	IDR	2023-05-10	29
583	2	expense	consulting	1186000.00	IDR	2025-12-10	\N
584	2	expense	training	57957000.00	IDR	2025-11-29	38
585	2	expense	marketing_spend	49535000.00	IDR	2025-09-13	35
586	2	expense	marketing_spend	51384000.00	IDR	2023-04-22	45
587	2	revenue	subscription_revenue	255256000.00	IDR	2023-12-05	43
588	2	revenue	consulting_income	163714000.00	IDR	2023-04-14	36
589	2	expense	training	51537000.00	IDR	2023-06-11	35
590	2	expense	training	35958000.00	IDR	2025-07-04	\N
591	2	expense	office_supplies	59670000.00	IDR	2025-04-24	40
592	2	revenue	client_payment	413825000.00	IDR	2025-11-07	37
593	2	expense	marketing_spend	53784000.00	IDR	2025-01-14	\N
594	2	expense	software	67577000.00	IDR	2025-01-14	43
595	2	expense	travel	7975000.00	IDR	2024-11-30	28
596	2	expense	marketing_spend	77162000.00	IDR	2025-02-04	44
597	2	expense	travel	71771000.00	IDR	2023-08-08	41
598	2	expense	software	15166000.00	IDR	2025-03-15	\N
599	2	revenue	subscription_revenue	359810000.00	IDR	2023-04-06	41
600	2	expense	marketing_spend	47187000.00	IDR	2025-07-25	42
601	2	expense	training	10944000.00	IDR	2023-04-10	44
602	2	expense	office_supplies	67138000.00	IDR	2023-12-29	44
603	2	expense	software	58493000.00	IDR	2024-10-21	40
604	2	expense	office_supplies	33609000.00	IDR	2024-07-14	35
605	2	expense	consulting	77645000.00	IDR	2023-10-10	32
606	2	expense	marketing_spend	70938000.00	IDR	2024-10-04	45
607	2	expense	training	50680000.00	IDR	2024-12-08	37
608	2	expense	software	78511000.00	IDR	2025-10-28	33
609	2	expense	marketing_spend	25926000.00	IDR	2025-09-10	39
610	2	expense	marketing_spend	56868000.00	IDR	2024-08-08	45
611	2	expense	office_supplies	64703000.00	IDR	2025-02-19	28
612	2	revenue	client_payment	103952000.00	IDR	2024-08-09	33
613	2	expense	software	67183000.00	IDR	2024-02-22	37
614	2	expense	travel	28823000.00	IDR	2024-04-04	45
615	2	expense	training	31233000.00	IDR	2023-04-07	37
616	2	expense	office_supplies	33442000.00	IDR	2023-04-21	38
617	2	revenue	licensing	105528000.00	IDR	2025-06-26	\N
618	2	expense	marketing_spend	56429000.00	IDR	2024-02-07	46
619	2	expense	software	23675000.00	IDR	2024-01-18	30
620	2	expense	marketing_spend	41205000.00	IDR	2024-07-25	41
621	2	expense	software	13042000.00	IDR	2024-11-07	28
623	2	expense	marketing_spend	49326000.00	IDR	2025-01-03	43
624	2	revenue	licensing	265071000.00	IDR	2025-12-02	\N
625	2	revenue	subscription_revenue	210886000.00	IDR	2024-12-16	30
626	2	revenue	subscription_revenue	333351000.00	IDR	2024-03-23	37
627	2	expense	training	42534000.00	IDR	2023-01-19	\N
628	2	revenue	licensing	225605000.00	IDR	2024-05-14	\N
629	2	expense	marketing_spend	70876000.00	IDR	2025-03-01	31
630	2	expense	marketing_spend	22770000.00	IDR	2025-02-06	\N
631	2	expense	training	35755000.00	IDR	2024-10-18	34
632	2	expense	travel	13558000.00	IDR	2025-12-28	\N
633	2	revenue	client_payment	109337000.00	IDR	2025-05-18	34
634	2	expense	software	43113000.00	IDR	2023-05-28	41
635	2	expense	software	2095000.00	IDR	2024-11-10	\N
636	2	revenue	client_payment	31863000.00	IDR	2023-05-25	45
637	2	expense	software	72897000.00	IDR	2025-04-08	42
638	2	expense	travel	31282000.00	IDR	2023-05-10	28
639	2	expense	training	3832000.00	IDR	2023-05-29	\N
640	2	expense	training	8670000.00	IDR	2023-06-27	37
641	2	expense	office_supplies	30637000.00	IDR	2025-08-28	28
642	2	revenue	subscription_revenue	72509000.00	IDR	2024-08-27	45
643	2	expense	software	23985000.00	IDR	2025-02-03	\N
644	2	expense	travel	44371000.00	IDR	2023-03-27	31
645	2	revenue	consulting_income	270890000.00	IDR	2024-09-16	\N
646	2	revenue	licensing	109810000.00	IDR	2025-11-15	\N
647	2	revenue	subscription_revenue	114290000.00	IDR	2023-08-23	34
648	2	revenue	client_payment	426437000.00	IDR	2025-08-02	\N
649	2	expense	travel	23394000.00	IDR	2024-02-09	31
650	2	expense	office_supplies	76133000.00	IDR	2023-07-24	35
651	2	expense	travel	72029000.00	IDR	2024-11-03	42
652	2	expense	consulting	55538000.00	IDR	2025-01-16	46
653	2	expense	office_supplies	13657000.00	IDR	2025-06-12	35
654	2	expense	consulting	10918000.00	IDR	2025-08-05	43
655	2	expense	consulting	39060000.00	IDR	2024-07-28	30
656	2	expense	software	71326000.00	IDR	2023-06-04	30
657	2	expense	training	50604000.00	IDR	2025-04-09	46
658	2	expense	software	72523000.00	IDR	2025-08-24	45
659	2	expense	software	29392000.00	IDR	2024-08-18	46
660	2	revenue	client_payment	201409000.00	IDR	2023-12-06	35
661	2	expense	software	35808000.00	IDR	2023-10-27	46
662	2	expense	office_supplies	75146000.00	IDR	2024-04-19	43
663	2	revenue	licensing	120839000.00	IDR	2025-01-09	44
664	2	expense	office_supplies	70548000.00	IDR	2023-07-31	38
665	2	expense	training	50759000.00	IDR	2023-12-23	36
666	2	expense	office_supplies	29351000.00	IDR	2025-11-24	30
667	2	expense	software	41406000.00	IDR	2025-09-24	39
668	2	expense	training	726000.00	IDR	2023-10-12	\N
669	2	expense	software	6352000.00	IDR	2023-11-04	34
670	2	revenue	licensing	303000000.00	IDR	2025-04-29	35
671	2	expense	marketing_spend	9244000.00	IDR	2024-03-07	43
672	2	expense	marketing_spend	66703000.00	IDR	2023-09-19	29
673	2	expense	software	10951000.00	IDR	2023-10-28	46
674	2	revenue	licensing	461611000.00	IDR	2023-02-08	40
675	2	expense	marketing_spend	53007000.00	IDR	2024-03-19	30
676	2	expense	office_supplies	69411000.00	IDR	2023-10-20	41
677	2	expense	software	49932000.00	IDR	2024-12-02	33
678	2	expense	training	47330000.00	IDR	2023-09-28	40
679	2	revenue	subscription_revenue	263742000.00	IDR	2025-05-09	\N
680	2	expense	training	7885000.00	IDR	2025-12-24	29
681	2	expense	travel	7637000.00	IDR	2023-01-03	45
682	2	expense	marketing_spend	52009000.00	IDR	2023-03-30	39
683	2	expense	office_supplies	18513000.00	IDR	2024-12-18	40
684	2	expense	marketing_spend	72647000.00	IDR	2023-07-20	46
685	2	expense	consulting	38276000.00	IDR	2024-08-03	30
686	2	expense	training	32810000.00	IDR	2025-12-06	28
687	2	revenue	client_payment	190640000.00	IDR	2025-04-17	38
688	2	expense	software	34201000.00	IDR	2025-05-17	36
689	2	expense	training	22190000.00	IDR	2025-04-26	34
690	2	expense	training	38701000.00	IDR	2025-09-17	45
691	2	expense	consulting	46297000.00	IDR	2023-10-10	40
692	2	expense	marketing_spend	9703000.00	IDR	2023-07-25	33
693	2	revenue	consulting_income	394110000.00	IDR	2023-11-26	29
694	2	expense	marketing_spend	622000.00	IDR	2023-07-06	\N
695	2	expense	office_supplies	74084000.00	IDR	2024-06-22	30
696	2	revenue	client_payment	306469000.00	IDR	2025-12-03	40
697	2	expense	training	4786000.00	IDR	2023-12-25	\N
698	2	expense	office_supplies	1055000.00	IDR	2025-11-27	\N
699	2	expense	travel	62760000.00	IDR	2023-12-14	35
700	2	expense	consulting	19293000.00	IDR	2023-06-27	33
701	2	expense	office_supplies	28380000.00	IDR	2024-02-15	46
702	2	expense	marketing_spend	56349000.00	IDR	2024-08-05	\N
703	2	expense	training	73218000.00	IDR	2024-04-08	36
704	2	expense	software	36490000.00	IDR	2024-06-18	28
705	2	revenue	client_payment	281522000.00	IDR	2023-08-28	38
706	2	expense	consulting	70114000.00	IDR	2024-05-27	46
707	2	expense	office_supplies	45141000.00	IDR	2025-07-28	38
708	2	expense	training	68989000.00	IDR	2023-05-19	36
709	2	expense	software	54218000.00	IDR	2025-04-24	38
710	2	expense	training	42945000.00	IDR	2024-05-23	36
711	2	expense	office_supplies	53961000.00	IDR	2024-01-01	30
712	2	expense	consulting	17642000.00	IDR	2024-01-25	33
713	2	expense	software	18942000.00	IDR	2024-02-28	36
714	2	revenue	subscription_revenue	418986000.00	IDR	2023-09-03	31
715	2	expense	marketing_spend	76471000.00	IDR	2023-03-28	28
716	2	expense	consulting	49729000.00	IDR	2024-07-16	46
717	2	expense	training	22565000.00	IDR	2023-09-20	46
718	2	revenue	consulting_income	241768000.00	IDR	2024-12-12	44
719	2	expense	marketing_spend	62117000.00	IDR	2025-11-27	31
720	2	expense	marketing_spend	872000.00	IDR	2024-03-07	\N
721	2	expense	travel	26170000.00	IDR	2024-01-19	36
722	2	expense	software	21699000.00	IDR	2024-12-03	\N
723	2	expense	office_supplies	34031000.00	IDR	2025-01-17	39
724	2	expense	consulting	36168000.00	IDR	2024-04-13	46
725	2	expense	marketing_spend	21742000.00	IDR	2025-02-19	41
933	2	expense	training	2378000.00	IDR	2025-09-19	\N
726	2	revenue	subscription_revenue	239129000.00	IDR	2025-10-20	41
727	2	revenue	licensing	393740000.00	IDR	2023-04-08	45
728	2	expense	marketing_spend	13235000.00	IDR	2025-09-02	36
729	2	expense	travel	36098000.00	IDR	2025-01-07	39
730	2	expense	consulting	27662000.00	IDR	2024-02-12	39
731	2	expense	marketing_spend	52001000.00	IDR	2024-12-28	37
732	2	expense	training	39102000.00	IDR	2025-02-19	30
733	2	expense	office_supplies	50611000.00	IDR	2024-11-21	33
734	2	expense	training	45817000.00	IDR	2023-06-12	30
735	2	revenue	subscription_revenue	160174000.00	IDR	2025-03-20	36
736	2	expense	office_supplies	62522000.00	IDR	2025-12-02	\N
737	2	expense	office_supplies	13552000.00	IDR	2023-09-14	\N
738	2	expense	marketing_spend	20281000.00	IDR	2024-03-07	30
739	2	revenue	client_payment	52299000.00	IDR	2025-08-27	\N
740	2	expense	travel	61721000.00	IDR	2023-08-01	30
741	2	expense	software	6928000.00	IDR	2025-03-09	\N
742	2	expense	software	59060000.00	IDR	2023-09-26	32
743	2	expense	software	2480000.00	IDR	2024-12-31	\N
744	2	expense	consulting	69166000.00	IDR	2024-07-11	45
745	2	expense	software	77569000.00	IDR	2025-07-24	33
746	2	expense	marketing_spend	70208000.00	IDR	2024-09-26	45
747	2	expense	office_supplies	43266000.00	IDR	2024-09-22	42
748	2	expense	consulting	12626000.00	IDR	2023-10-07	44
749	2	expense	office_supplies	42901000.00	IDR	2025-09-04	43
750	2	expense	office_supplies	63878000.00	IDR	2025-02-04	28
751	2	revenue	consulting_income	200402000.00	IDR	2025-02-13	40
752	2	revenue	client_payment	214008000.00	IDR	2024-08-06	36
753	2	expense	training	64743000.00	IDR	2024-01-09	30
754	2	revenue	client_payment	320262000.00	IDR	2025-10-04	36
755	2	revenue	client_payment	80314000.00	IDR	2023-02-15	\N
756	2	revenue	client_payment	144647000.00	IDR	2023-01-17	42
757	2	revenue	subscription_revenue	12289000.00	IDR	2024-09-30	41
758	2	expense	office_supplies	79837000.00	IDR	2024-11-07	29
759	2	revenue	subscription_revenue	32739000.00	IDR	2025-08-20	30
760	2	revenue	licensing	409539000.00	IDR	2024-05-24	31
761	2	expense	office_supplies	19924000.00	IDR	2024-02-12	\N
762	2	expense	travel	41787000.00	IDR	2025-08-26	\N
763	2	expense	consulting	74910000.00	IDR	2025-12-02	29
764	2	revenue	consulting_income	321067000.00	IDR	2024-03-22	29
765	2	expense	software	50706000.00	IDR	2024-07-19	33
766	2	expense	office_supplies	63174000.00	IDR	2025-08-31	29
767	2	expense	software	29838000.00	IDR	2025-10-20	33
768	2	revenue	licensing	465770000.00	IDR	2023-05-03	\N
769	2	revenue	subscription_revenue	352157000.00	IDR	2025-09-26	32
770	2	revenue	licensing	403735000.00	IDR	2023-02-13	34
771	2	expense	consulting	58007000.00	IDR	2025-09-20	29
772	2	expense	training	23718000.00	IDR	2024-01-18	34
773	2	expense	consulting	58646000.00	IDR	2023-11-25	45
774	2	revenue	subscription_revenue	227445000.00	IDR	2025-01-21	45
775	2	expense	marketing_spend	40575000.00	IDR	2025-01-15	28
776	2	expense	software	25791000.00	IDR	2025-03-04	45
777	2	revenue	consulting_income	384038000.00	IDR	2024-10-22	37
778	2	expense	consulting	9015000.00	IDR	2023-03-31	30
779	2	expense	software	14455000.00	IDR	2025-09-21	31
780	2	revenue	client_payment	287651000.00	IDR	2025-12-12	43
781	2	expense	training	20624000.00	IDR	2023-01-27	30
782	2	expense	software	52529000.00	IDR	2023-06-13	\N
783	2	expense	marketing_spend	5044000.00	IDR	2025-01-25	41
784	2	expense	travel	65927000.00	IDR	2023-05-25	29
785	2	expense	travel	75579000.00	IDR	2023-07-18	\N
786	2	revenue	subscription_revenue	268172000.00	IDR	2024-05-24	44
787	2	expense	software	44762000.00	IDR	2025-01-03	31
788	2	expense	marketing_spend	53286000.00	IDR	2023-12-08	\N
789	2	expense	training	32244000.00	IDR	2025-12-29	33
790	2	expense	office_supplies	74695000.00	IDR	2024-10-26	\N
791	2	expense	office_supplies	61182000.00	IDR	2024-05-07	38
792	2	expense	software	30130000.00	IDR	2025-01-07	36
793	2	expense	office_supplies	76794000.00	IDR	2024-08-05	29
794	2	expense	training	10980000.00	IDR	2023-01-14	\N
795	2	expense	software	17343000.00	IDR	2025-11-13	36
796	2	expense	training	12546000.00	IDR	2023-11-16	39
797	2	revenue	licensing	445365000.00	IDR	2024-09-07	36
798	2	revenue	consulting_income	286687000.00	IDR	2024-10-26	30
799	2	expense	software	39164000.00	IDR	2023-07-15	\N
800	2	expense	consulting	3182000.00	IDR	2025-02-20	\N
801	2	revenue	client_payment	461326000.00	IDR	2025-05-03	41
802	2	expense	travel	69609000.00	IDR	2025-02-22	28
803	2	revenue	client_payment	163062000.00	IDR	2025-10-25	38
804	2	expense	software	4231000.00	IDR	2025-03-15	\N
805	2	expense	training	46105000.00	IDR	2024-08-16	41
806	2	expense	software	10749000.00	IDR	2023-04-11	46
807	2	expense	consulting	6989000.00	IDR	2023-10-04	32
808	2	expense	software	39131000.00	IDR	2025-12-09	34
809	2	revenue	client_payment	136797000.00	IDR	2023-07-03	46
810	2	revenue	consulting_income	214653000.00	IDR	2024-12-06	38
811	2	expense	travel	61621000.00	IDR	2025-06-24	39
812	2	expense	office_supplies	3781000.00	IDR	2024-04-23	\N
813	2	revenue	licensing	82216000.00	IDR	2023-08-19	30
814	2	expense	software	75925000.00	IDR	2024-08-12	\N
815	2	revenue	client_payment	156033000.00	IDR	2024-03-04	38
816	2	expense	software	16463000.00	IDR	2025-09-16	36
817	2	expense	software	55667000.00	IDR	2025-12-14	40
818	2	revenue	subscription_revenue	34754000.00	IDR	2023-04-19	36
819	2	expense	travel	5515000.00	IDR	2023-08-09	39
820	2	revenue	consulting_income	119428000.00	IDR	2024-10-08	31
821	2	expense	training	42619000.00	IDR	2025-07-26	44
822	2	expense	marketing_spend	1915000.00	IDR	2024-05-21	\N
823	2	expense	consulting	26819000.00	IDR	2023-02-07	33
824	2	expense	consulting	28559000.00	IDR	2024-07-18	44
825	2	expense	marketing_spend	20763000.00	IDR	2024-07-27	28
826	2	revenue	licensing	449102000.00	IDR	2025-02-21	30
827	2	expense	marketing_spend	49073000.00	IDR	2025-05-04	35
828	2	revenue	subscription_revenue	216100000.00	IDR	2025-07-08	38
829	2	expense	software	52267000.00	IDR	2023-10-10	34
830	2	expense	marketing_spend	71912000.00	IDR	2025-05-30	\N
831	2	expense	software	52567000.00	IDR	2024-10-12	33
832	2	revenue	client_payment	96147000.00	IDR	2023-03-02	32
833	2	expense	office_supplies	76903000.00	IDR	2023-11-08	36
834	2	expense	travel	10697000.00	IDR	2024-04-17	36
835	2	expense	software	55053000.00	IDR	2023-10-02	43
836	2	expense	training	37607000.00	IDR	2025-03-04	33
837	2	expense	software	13270000.00	IDR	2023-01-31	41
838	2	expense	office_supplies	17960000.00	IDR	2024-02-23	34
839	2	revenue	consulting_income	434229000.00	IDR	2025-07-26	38
840	2	expense	office_supplies	32508000.00	IDR	2024-10-02	40
841	2	expense	marketing_spend	45840000.00	IDR	2025-12-02	29
842	2	revenue	consulting_income	414370000.00	IDR	2025-11-28	35
843	2	expense	marketing_spend	3332000.00	IDR	2025-03-04	\N
844	2	expense	marketing_spend	77015000.00	IDR	2025-03-26	42
845	2	expense	consulting	37016000.00	IDR	2025-11-24	29
846	2	expense	office_supplies	66426000.00	IDR	2023-08-20	44
847	2	revenue	subscription_revenue	199568000.00	IDR	2024-01-02	28
848	2	expense	marketing_spend	71684000.00	IDR	2023-07-04	\N
849	2	expense	marketing_spend	51956000.00	IDR	2023-09-11	33
850	2	revenue	consulting_income	318866000.00	IDR	2025-11-13	40
851	2	expense	software	30419000.00	IDR	2024-11-17	33
852	2	expense	marketing_spend	69041000.00	IDR	2024-01-02	32
853	2	expense	travel	33683000.00	IDR	2024-08-14	42
854	2	expense	travel	71904000.00	IDR	2023-01-08	\N
855	2	expense	consulting	1174000.00	IDR	2025-10-16	\N
856	2	expense	training	64635000.00	IDR	2024-05-02	43
857	2	revenue	consulting_income	229601000.00	IDR	2024-05-16	28
858	2	expense	consulting	49657000.00	IDR	2023-04-11	34
859	2	revenue	client_payment	328372000.00	IDR	2024-09-03	29
860	2	expense	travel	4113000.00	IDR	2025-05-03	\N
861	2	expense	software	53833000.00	IDR	2023-12-30	46
862	2	expense	marketing_spend	46402000.00	IDR	2023-07-10	\N
863	2	expense	consulting	29612000.00	IDR	2025-05-25	30
864	2	expense	travel	23568000.00	IDR	2024-11-05	36
865	2	expense	training	16946000.00	IDR	2023-08-12	29
866	2	expense	marketing_spend	42410000.00	IDR	2025-05-24	37
867	2	expense	consulting	20921000.00	IDR	2023-09-23	39
868	2	expense	office_supplies	41673000.00	IDR	2024-01-04	43
869	2	expense	software	56745000.00	IDR	2023-01-04	\N
870	2	revenue	consulting_income	314603000.00	IDR	2025-04-29	34
871	2	expense	consulting	28102000.00	IDR	2023-01-24	34
872	2	expense	marketing_spend	22674000.00	IDR	2024-09-06	37
873	2	expense	consulting	61409000.00	IDR	2024-11-30	38
874	2	expense	training	49356000.00	IDR	2024-02-02	33
875	2	expense	consulting	73798000.00	IDR	2023-03-14	43
876	2	expense	office_supplies	12600000.00	IDR	2024-11-17	45
877	2	expense	office_supplies	74238000.00	IDR	2024-09-05	44
878	2	expense	marketing_spend	25377000.00	IDR	2024-11-10	34
879	2	expense	consulting	5484000.00	IDR	2024-11-25	28
880	2	expense	marketing_spend	42835000.00	IDR	2024-01-19	40
881	2	expense	consulting	56480000.00	IDR	2024-07-10	29
882	2	expense	office_supplies	70188000.00	IDR	2024-03-18	37
883	2	expense	software	9156000.00	IDR	2023-07-09	34
884	2	expense	travel	63962000.00	IDR	2023-11-12	\N
885	2	revenue	consulting_income	367558000.00	IDR	2023-10-21	38
886	2	expense	travel	65807000.00	IDR	2023-09-29	\N
887	2	revenue	client_payment	232387000.00	IDR	2023-08-26	44
888	2	revenue	client_payment	345091000.00	IDR	2024-11-13	30
889	2	expense	travel	8428000.00	IDR	2023-02-16	37
890	2	expense	consulting	51180000.00	IDR	2024-01-30	34
891	2	expense	training	25668000.00	IDR	2024-07-12	31
892	2	revenue	licensing	61658000.00	IDR	2025-11-18	\N
893	2	revenue	licensing	276936000.00	IDR	2024-05-16	37
894	2	revenue	licensing	308565000.00	IDR	2023-04-14	42
895	2	revenue	consulting_income	452130000.00	IDR	2023-04-21	40
896	2	revenue	consulting_income	93597000.00	IDR	2025-07-02	46
897	2	expense	consulting	26720000.00	IDR	2023-06-10	45
898	2	expense	office_supplies	45510000.00	IDR	2023-07-19	42
899	2	expense	marketing_spend	51625000.00	IDR	2024-04-19	43
900	2	expense	software	68915000.00	IDR	2025-03-13	39
901	2	revenue	licensing	395445000.00	IDR	2025-07-17	\N
902	2	expense	travel	38132000.00	IDR	2023-12-16	42
903	2	expense	consulting	48434000.00	IDR	2025-04-10	31
904	2	expense	travel	26204000.00	IDR	2025-12-27	37
905	2	expense	training	33193000.00	IDR	2023-11-22	45
906	2	expense	office_supplies	5472000.00	IDR	2025-06-01	46
907	2	expense	office_supplies	45463000.00	IDR	2023-12-21	35
908	2	expense	travel	59201000.00	IDR	2023-08-23	43
909	2	expense	office_supplies	26165000.00	IDR	2023-12-27	42
910	2	expense	office_supplies	5755000.00	IDR	2024-11-01	40
911	2	expense	marketing_spend	5106000.00	IDR	2023-01-01	32
912	2	expense	marketing_spend	12107000.00	IDR	2025-07-04	40
913	2	revenue	licensing	153369000.00	IDR	2025-06-09	37
914	2	expense	consulting	79225000.00	IDR	2025-04-07	44
915	2	expense	consulting	5180000.00	IDR	2023-04-19	\N
916	2	revenue	licensing	59301000.00	IDR	2024-04-26	28
917	2	expense	training	31663000.00	IDR	2025-04-11	40
918	2	expense	training	17055000.00	IDR	2024-01-21	32
919	2	expense	consulting	67229000.00	IDR	2023-10-03	32
920	2	revenue	client_payment	76278000.00	IDR	2025-06-13	\N
921	2	expense	software	6956000.00	IDR	2025-07-22	41
922	2	expense	marketing_spend	48433000.00	IDR	2025-07-19	33
923	2	expense	training	65642000.00	IDR	2024-01-16	35
924	2	expense	travel	46319000.00	IDR	2025-10-24	35
925	2	expense	training	46193000.00	IDR	2025-09-16	29
926	2	expense	travel	46505000.00	IDR	2023-06-13	\N
927	2	revenue	licensing	235143000.00	IDR	2024-05-17	30
928	2	expense	marketing_spend	53166000.00	IDR	2024-10-01	45
929	2	expense	consulting	42896000.00	IDR	2025-11-15	42
930	2	expense	training	58758000.00	IDR	2024-08-15	37
931	2	revenue	licensing	364851000.00	IDR	2025-08-27	29
932	2	expense	training	4319000.00	IDR	2024-08-20	\N
934	2	revenue	client_payment	426465000.00	IDR	2024-07-29	32
935	2	expense	consulting	1333000.00	IDR	2023-08-17	\N
936	2	expense	training	59170000.00	IDR	2023-12-26	39
937	2	expense	marketing_spend	19048000.00	IDR	2023-03-09	44
938	2	expense	travel	77394000.00	IDR	2025-10-12	32
939	2	expense	office_supplies	61675000.00	IDR	2023-12-09	42
940	2	revenue	licensing	31891000.00	IDR	2023-04-18	31
941	2	revenue	consulting_income	240735000.00	IDR	2024-04-23	45
942	2	expense	marketing_spend	31328000.00	IDR	2025-06-09	44
943	2	revenue	consulting_income	194092000.00	IDR	2023-03-26	44
944	2	revenue	licensing	478311000.00	IDR	2024-11-17	36
945	2	expense	travel	20576000.00	IDR	2024-05-10	42
946	2	expense	training	61686000.00	IDR	2024-10-03	33
947	2	expense	marketing_spend	876000.00	IDR	2023-05-20	\N
948	2	revenue	client_payment	265006000.00	IDR	2024-03-25	39
949	2	expense	consulting	15608000.00	IDR	2023-04-27	30
950	2	expense	marketing_spend	71539000.00	IDR	2023-09-03	31
951	2	revenue	subscription_revenue	191099000.00	IDR	2024-01-14	46
952	2	expense	marketing_spend	14904000.00	IDR	2025-07-17	30
953	2	expense	consulting	61595000.00	IDR	2024-06-11	38
954	2	revenue	client_payment	142257000.00	IDR	2024-11-12	40
955	2	expense	consulting	76457000.00	IDR	2023-05-23	42
956	2	expense	software	48902000.00	IDR	2023-08-11	43
957	2	revenue	consulting_income	113101000.00	IDR	2024-06-14	42
958	2	revenue	client_payment	39854000.00	IDR	2023-02-08	42
959	2	expense	software	52299000.00	IDR	2025-03-10	29
960	2	expense	marketing_spend	26521000.00	IDR	2025-11-21	28
961	2	expense	office_supplies	38356000.00	IDR	2024-04-07	30
962	2	revenue	consulting_income	64996000.00	IDR	2024-11-13	39
963	2	expense	office_supplies	4605000.00	IDR	2023-07-05	\N
964	2	expense	consulting	6620000.00	IDR	2024-02-20	37
965	2	revenue	client_payment	483919000.00	IDR	2025-03-09	37
966	2	expense	marketing_spend	55170000.00	IDR	2024-01-24	42
967	2	revenue	subscription_revenue	17555000.00	IDR	2024-05-03	\N
968	2	expense	travel	63461000.00	IDR	2025-12-29	43
969	2	expense	office_supplies	77333000.00	IDR	2023-04-25	38
970	2	expense	marketing_spend	3617000.00	IDR	2023-08-31	\N
971	2	revenue	consulting_income	470344000.00	IDR	2023-11-02	\N
972	2	expense	software	74000000.00	IDR	2025-09-28	32
973	2	expense	office_supplies	72593000.00	IDR	2023-09-25	35
974	2	revenue	client_payment	452808000.00	IDR	2025-07-23	31
975	2	expense	training	5304000.00	IDR	2025-10-15	31
976	2	expense	training	17802000.00	IDR	2024-11-21	41
977	2	expense	marketing_spend	54336000.00	IDR	2023-10-09	46
978	2	expense	software	61185000.00	IDR	2023-05-10	38
979	2	revenue	subscription_revenue	379987000.00	IDR	2023-12-04	39
980	2	expense	training	3448000.00	IDR	2023-07-24	\N
981	2	expense	marketing_spend	49073000.00	IDR	2025-09-24	28
982	2	revenue	client_payment	93809000.00	IDR	2024-08-04	46
983	2	expense	office_supplies	55450000.00	IDR	2025-12-07	36
984	3	expense	software	48921000.00	IDR	2025-10-20	52
985	3	expense	travel	50250000.00	IDR	2025-05-07	58
986	3	revenue	subscription_revenue	99992000.00	IDR	2023-07-15	\N
987	3	expense	training	40702000.00	IDR	2024-07-20	53
988	3	revenue	client_payment	399323000.00	IDR	2025-10-15	62
989	3	revenue	client_payment	31744000.00	IDR	2025-06-09	53
990	3	expense	training	64451000.00	IDR	2023-08-02	48
991	3	expense	training	14236000.00	IDR	2025-11-20	62
992	3	revenue	subscription_revenue	362095000.00	IDR	2025-05-08	57
993	3	revenue	licensing	118881000.00	IDR	2023-07-20	54
994	3	revenue	consulting_income	435594000.00	IDR	2023-05-31	54
995	3	expense	office_supplies	4536000.00	IDR	2025-06-11	\N
996	3	revenue	consulting_income	93140000.00	IDR	2024-02-02	61
997	3	expense	consulting	16336000.00	IDR	2024-07-28	48
998	3	revenue	consulting_income	231997000.00	IDR	2024-03-26	57
999	3	expense	training	12712000.00	IDR	2024-04-15	52
1000	3	revenue	consulting_income	431789000.00	IDR	2025-08-05	62
1001	3	expense	marketing_spend	34363000.00	IDR	2024-05-22	\N
1002	3	expense	training	17948000.00	IDR	2023-11-02	\N
1003	3	expense	travel	33538000.00	IDR	2025-10-29	62
1004	3	revenue	consulting_income	242238000.00	IDR	2025-07-15	50
1005	3	expense	travel	44767000.00	IDR	2024-03-22	60
1006	3	revenue	licensing	123336000.00	IDR	2023-02-02	\N
1007	3	expense	consulting	13112000.00	IDR	2025-07-20	47
1008	3	expense	software	69961000.00	IDR	2025-08-08	58
1009	3	expense	travel	68859000.00	IDR	2025-12-23	57
1010	3	revenue	consulting_income	377680000.00	IDR	2024-02-29	64
1011	3	expense	travel	49712000.00	IDR	2025-11-20	48
1012	3	expense	marketing_spend	29246000.00	IDR	2025-01-18	59
1013	3	expense	travel	29373000.00	IDR	2023-05-18	64
1014	3	expense	software	11245000.00	IDR	2023-08-21	64
1015	3	expense	marketing_spend	75144000.00	IDR	2024-04-06	53
1016	3	expense	consulting	40385000.00	IDR	2023-05-10	48
1017	3	expense	office_supplies	39001000.00	IDR	2025-08-20	50
1018	3	expense	marketing_spend	66065000.00	IDR	2025-07-14	\N
1019	3	expense	marketing_spend	75640000.00	IDR	2024-01-21	49
1020	3	expense	office_supplies	7167000.00	IDR	2024-08-13	52
1021	3	expense	travel	8927000.00	IDR	2025-10-13	51
1022	3	revenue	subscription_revenue	262740000.00	IDR	2025-05-03	56
1023	3	expense	training	74551000.00	IDR	2025-06-28	60
1024	3	expense	travel	23463000.00	IDR	2025-11-30	54
1025	3	expense	office_supplies	46381000.00	IDR	2025-09-22	57
1026	3	expense	marketing_spend	42507000.00	IDR	2024-09-14	61
1027	3	expense	consulting	13905000.00	IDR	2025-01-31	62
1028	3	expense	travel	12037000.00	IDR	2023-11-26	52
1029	3	expense	consulting	14746000.00	IDR	2023-11-27	51
1030	3	revenue	client_payment	496918000.00	IDR	2024-06-17	61
1031	3	expense	software	45086000.00	IDR	2024-12-05	57
1032	3	revenue	consulting_income	272234000.00	IDR	2023-09-06	56
1033	3	expense	office_supplies	74499000.00	IDR	2024-10-17	61
1034	3	revenue	licensing	325386000.00	IDR	2023-10-29	56
1035	3	expense	marketing_spend	72569000.00	IDR	2025-09-07	50
1036	3	expense	software	54305000.00	IDR	2025-04-02	47
1037	3	expense	software	35789000.00	IDR	2024-02-04	48
1038	3	expense	software	62546000.00	IDR	2023-02-16	53
1039	3	revenue	consulting_income	340146000.00	IDR	2025-11-14	\N
1040	3	expense	office_supplies	25557000.00	IDR	2025-01-09	48
1041	3	expense	marketing_spend	68334000.00	IDR	2023-01-25	58
1042	3	expense	consulting	24785000.00	IDR	2023-06-29	64
1043	3	revenue	consulting_income	372056000.00	IDR	2024-08-14	61
1044	3	revenue	consulting_income	365660000.00	IDR	2023-10-22	49
1045	3	revenue	consulting_income	494249000.00	IDR	2023-05-16	57
1046	3	expense	training	60538000.00	IDR	2024-07-13	60
1047	3	expense	training	37077000.00	IDR	2024-02-13	51
1048	3	revenue	consulting_income	148284000.00	IDR	2024-09-14	56
1049	3	expense	marketing_spend	37183000.00	IDR	2023-11-12	47
1050	3	expense	marketing_spend	66773000.00	IDR	2025-05-04	56
1051	3	revenue	subscription_revenue	19079000.00	IDR	2023-05-17	62
1052	3	expense	consulting	46569000.00	IDR	2025-09-01	55
1053	3	expense	travel	29982000.00	IDR	2024-06-15	47
1054	3	revenue	client_payment	77338000.00	IDR	2025-01-01	51
1055	3	revenue	licensing	183776000.00	IDR	2023-04-10	58
1056	3	expense	training	51188000.00	IDR	2024-01-11	53
1057	3	expense	training	60260000.00	IDR	2024-09-08	57
1058	3	expense	marketing_spend	55130000.00	IDR	2023-10-22	58
1059	3	revenue	licensing	189642000.00	IDR	2023-11-30	57
1060	3	revenue	subscription_revenue	254175000.00	IDR	2025-12-12	64
1061	3	expense	marketing_spend	44179000.00	IDR	2025-05-04	50
1062	3	expense	travel	9502000.00	IDR	2025-09-09	47
1063	3	expense	marketing_spend	29133000.00	IDR	2024-12-01	63
1064	3	revenue	licensing	19236000.00	IDR	2023-09-21	54
1065	3	expense	software	55106000.00	IDR	2023-09-24	53
1066	3	expense	office_supplies	55327000.00	IDR	2023-02-08	49
1067	3	expense	office_supplies	3593000.00	IDR	2023-08-09	\N
1068	3	revenue	client_payment	237196000.00	IDR	2023-03-30	\N
1069	3	revenue	client_payment	378502000.00	IDR	2024-02-14	53
1070	3	revenue	licensing	19483000.00	IDR	2024-12-13	55
1071	3	expense	training	62508000.00	IDR	2023-05-20	63
1072	3	revenue	client_payment	266775000.00	IDR	2023-12-18	56
1073	3	expense	training	545000.00	IDR	2023-07-22	\N
1074	3	expense	training	68133000.00	IDR	2025-06-19	52
1075	3	expense	travel	14632000.00	IDR	2025-05-18	59
1076	3	revenue	subscription_revenue	206751000.00	IDR	2023-09-11	57
1077	3	expense	training	11046000.00	IDR	2023-03-25	56
1078	3	revenue	consulting_income	62283000.00	IDR	2025-06-28	56
1079	3	revenue	consulting_income	148842000.00	IDR	2024-01-22	\N
1080	3	expense	office_supplies	75139000.00	IDR	2025-10-03	47
1081	3	expense	office_supplies	35157000.00	IDR	2023-09-02	49
1082	3	revenue	consulting_income	349043000.00	IDR	2023-12-12	\N
1083	3	revenue	subscription_revenue	172623000.00	IDR	2023-09-09	59
1084	3	revenue	consulting_income	363974000.00	IDR	2025-03-30	55
1085	3	expense	marketing_spend	48333000.00	IDR	2025-11-13	62
1086	3	expense	office_supplies	8821000.00	IDR	2024-04-17	62
1087	3	expense	software	2572000.00	IDR	2023-04-19	\N
1088	3	expense	office_supplies	54313000.00	IDR	2025-02-22	\N
1089	3	expense	consulting	12388000.00	IDR	2023-06-06	50
1090	3	expense	training	61452000.00	IDR	2024-08-24	53
1091	3	expense	office_supplies	40483000.00	IDR	2023-02-06	64
1092	3	expense	travel	79259000.00	IDR	2023-09-01	\N
1093	3	expense	consulting	68259000.00	IDR	2023-03-09	48
1094	3	revenue	licensing	442927000.00	IDR	2023-10-03	60
1095	3	expense	office_supplies	39099000.00	IDR	2025-08-20	62
1096	3	expense	software	40633000.00	IDR	2025-02-12	62
1097	3	expense	consulting	61364000.00	IDR	2023-02-27	48
1098	3	expense	software	66987000.00	IDR	2024-11-29	47
1099	3	expense	office_supplies	27742000.00	IDR	2023-04-26	58
1100	3	expense	software	18923000.00	IDR	2023-05-15	49
1101	3	expense	travel	27140000.00	IDR	2023-03-18	57
1102	3	expense	office_supplies	45530000.00	IDR	2024-06-30	\N
1103	3	revenue	consulting_income	296055000.00	IDR	2025-02-12	\N
1104	3	expense	consulting	45889000.00	IDR	2024-02-26	50
1105	3	expense	training	64954000.00	IDR	2024-09-05	52
1106	3	expense	office_supplies	16300000.00	IDR	2024-03-14	49
1107	3	expense	travel	23926000.00	IDR	2023-07-08	54
1108	3	expense	training	7760000.00	IDR	2025-12-23	49
1109	3	expense	software	27916000.00	IDR	2025-10-30	56
1110	3	expense	office_supplies	53144000.00	IDR	2025-04-03	60
1111	3	expense	training	36368000.00	IDR	2023-02-08	52
1112	3	expense	training	69044000.00	IDR	2025-08-15	53
1113	3	expense	marketing_spend	42711000.00	IDR	2023-05-03	60
1114	3	expense	consulting	37106000.00	IDR	2025-06-10	56
1115	3	expense	travel	50787000.00	IDR	2024-08-10	55
1116	3	expense	consulting	55011000.00	IDR	2023-08-21	54
1117	3	revenue	client_payment	126565000.00	IDR	2025-09-21	61
1118	3	expense	office_supplies	33877000.00	IDR	2024-02-18	\N
1119	3	revenue	subscription_revenue	19425000.00	IDR	2023-12-27	55
1120	3	expense	travel	77110000.00	IDR	2023-04-24	47
1121	3	expense	travel	25250000.00	IDR	2025-04-13	49
1122	3	expense	marketing_spend	52663000.00	IDR	2024-04-28	51
1123	3	revenue	client_payment	263369000.00	IDR	2024-05-30	63
1124	3	expense	travel	19199000.00	IDR	2024-11-05	57
1125	3	expense	marketing_spend	31318000.00	IDR	2025-05-16	54
1126	3	revenue	client_payment	91701000.00	IDR	2025-06-19	\N
1127	3	expense	training	4663000.00	IDR	2025-12-28	\N
1128	3	expense	travel	25456000.00	IDR	2024-07-22	54
1129	3	expense	software	29167000.00	IDR	2023-02-13	56
1130	3	expense	training	2978000.00	IDR	2023-04-22	\N
1131	3	expense	marketing_spend	19326000.00	IDR	2025-01-13	56
1132	3	expense	marketing_spend	9940000.00	IDR	2025-06-25	\N
1133	3	expense	office_supplies	74215000.00	IDR	2024-09-08	\N
1134	3	revenue	subscription_revenue	152224000.00	IDR	2023-11-25	\N
1135	3	expense	marketing_spend	25511000.00	IDR	2023-03-11	60
1136	3	expense	travel	65891000.00	IDR	2025-08-22	\N
1137	3	expense	consulting	57447000.00	IDR	2023-07-25	\N
1138	3	expense	marketing_spend	21025000.00	IDR	2024-10-31	60
1139	3	expense	travel	61006000.00	IDR	2025-06-27	52
1140	3	expense	software	445000.00	IDR	2024-02-14	\N
1141	3	expense	consulting	46150000.00	IDR	2025-11-23	54
1142	3	expense	marketing_spend	61100000.00	IDR	2024-10-16	60
1143	3	expense	marketing_spend	10854000.00	IDR	2024-07-31	57
1144	3	revenue	consulting_income	186962000.00	IDR	2024-04-04	59
1145	3	revenue	client_payment	461941000.00	IDR	2023-07-02	54
1146	3	expense	software	21090000.00	IDR	2023-04-12	\N
1147	3	expense	office_supplies	48111000.00	IDR	2023-12-15	58
1148	3	expense	travel	1326000.00	IDR	2025-12-12	\N
1149	3	expense	office_supplies	66215000.00	IDR	2024-02-21	54
1150	3	revenue	licensing	147541000.00	IDR	2025-06-02	51
1151	3	expense	training	17402000.00	IDR	2025-05-06	53
1152	3	revenue	subscription_revenue	19243000.00	IDR	2024-04-27	\N
1153	3	expense	software	29697000.00	IDR	2023-06-25	61
1154	3	revenue	subscription_revenue	436365000.00	IDR	2025-03-25	\N
1155	3	expense	marketing_spend	30803000.00	IDR	2023-05-30	55
1156	3	revenue	client_payment	30796000.00	IDR	2025-08-22	\N
1157	3	expense	training	75158000.00	IDR	2023-04-04	\N
1158	3	revenue	consulting_income	154741000.00	IDR	2023-09-28	58
1159	3	expense	training	3482000.00	IDR	2024-01-03	\N
1160	3	expense	training	39529000.00	IDR	2023-09-28	61
1161	3	revenue	consulting_income	75189000.00	IDR	2023-09-19	48
1162	3	expense	consulting	59876000.00	IDR	2024-08-02	\N
1163	3	expense	consulting	49112000.00	IDR	2025-11-24	55
1164	3	expense	software	25380000.00	IDR	2023-11-06	\N
1165	3	expense	marketing_spend	51005000.00	IDR	2023-11-01	53
1166	3	revenue	subscription_revenue	22752000.00	IDR	2025-06-12	61
1167	3	revenue	consulting_income	25192000.00	IDR	2025-09-20	64
1168	3	expense	travel	67698000.00	IDR	2023-09-11	\N
1169	3	expense	software	69480000.00	IDR	2025-11-07	52
1170	3	expense	training	71293000.00	IDR	2025-12-13	47
1171	3	expense	software	33430000.00	IDR	2023-07-13	62
1172	3	expense	travel	22886000.00	IDR	2023-09-07	\N
1173	3	expense	training	74346000.00	IDR	2023-11-11	57
1174	3	revenue	consulting_income	416196000.00	IDR	2024-07-05	61
1175	3	expense	travel	26488000.00	IDR	2024-10-27	61
1176	3	expense	marketing_spend	72569000.00	IDR	2024-03-08	51
1177	3	expense	marketing_spend	22780000.00	IDR	2025-02-20	49
1178	3	revenue	licensing	93115000.00	IDR	2025-03-27	\N
1179	3	revenue	subscription_revenue	85656000.00	IDR	2023-11-12	56
1180	3	revenue	consulting_income	401545000.00	IDR	2023-09-26	56
1181	3	expense	travel	66598000.00	IDR	2025-07-01	62
1182	3	expense	office_supplies	21625000.00	IDR	2025-05-15	49
1183	3	expense	training	15071000.00	IDR	2023-03-24	49
1184	3	expense	office_supplies	54180000.00	IDR	2025-10-11	51
1185	3	expense	marketing_spend	42069000.00	IDR	2023-06-12	60
1186	3	expense	office_supplies	24171000.00	IDR	2024-09-07	\N
1187	3	expense	training	34333000.00	IDR	2023-06-06	64
1188	3	expense	training	8789000.00	IDR	2025-08-09	50
1189	3	expense	training	65063000.00	IDR	2025-10-28	49
1190	3	revenue	consulting_income	93878000.00	IDR	2023-04-03	59
1191	3	revenue	licensing	160403000.00	IDR	2024-06-26	61
1192	3	expense	software	17043000.00	IDR	2023-08-06	55
1193	3	expense	travel	667000.00	IDR	2023-08-27	\N
1194	3	revenue	consulting_income	232781000.00	IDR	2024-09-12	62
1195	3	expense	training	28986000.00	IDR	2024-09-11	59
1196	3	revenue	subscription_revenue	11869000.00	IDR	2024-01-21	47
1197	3	expense	software	38593000.00	IDR	2025-06-11	54
1198	3	expense	training	15435000.00	IDR	2023-10-31	61
1199	3	expense	travel	9493000.00	IDR	2025-06-30	\N
1200	3	expense	office_supplies	1766000.00	IDR	2025-07-09	\N
1201	3	expense	software	23728000.00	IDR	2023-04-15	59
1202	3	expense	travel	50507000.00	IDR	2025-10-12	60
1203	3	expense	training	58540000.00	IDR	2023-03-17	\N
1204	3	expense	office_supplies	41166000.00	IDR	2024-04-19	62
1205	3	expense	training	1718000.00	IDR	2024-10-08	\N
1206	3	expense	consulting	71452000.00	IDR	2023-08-28	62
1207	3	expense	marketing_spend	27872000.00	IDR	2023-11-27	47
1208	3	expense	software	37645000.00	IDR	2024-03-25	63
1209	3	expense	marketing_spend	27264000.00	IDR	2023-09-26	61
1210	3	expense	marketing_spend	56969000.00	IDR	2025-01-07	\N
1211	3	expense	software	49823000.00	IDR	2025-09-15	49
1212	3	revenue	subscription_revenue	82375000.00	IDR	2025-10-08	60
1213	3	expense	software	44635000.00	IDR	2025-01-04	\N
1214	3	expense	consulting	54219000.00	IDR	2023-03-07	63
1215	3	expense	consulting	34564000.00	IDR	2024-04-03	50
1216	3	expense	consulting	62834000.00	IDR	2024-07-01	64
1217	3	expense	marketing_spend	69921000.00	IDR	2023-04-14	50
1218	3	expense	office_supplies	63959000.00	IDR	2023-08-16	\N
1219	3	expense	training	48851000.00	IDR	2023-07-28	\N
1220	3	expense	travel	40683000.00	IDR	2024-02-25	50
1221	3	expense	software	58322000.00	IDR	2025-10-17	63
1222	3	expense	travel	12513000.00	IDR	2023-09-09	51
1223	3	expense	office_supplies	77577000.00	IDR	2024-05-17	47
1224	3	expense	office_supplies	27437000.00	IDR	2024-06-28	49
1225	3	expense	office_supplies	28979000.00	IDR	2025-12-20	51
1226	3	expense	software	11212000.00	IDR	2025-07-28	60
1227	3	expense	training	63610000.00	IDR	2025-06-25	47
1228	3	revenue	client_payment	360225000.00	IDR	2023-06-23	49
1229	3	expense	office_supplies	78559000.00	IDR	2025-03-16	48
1230	3	expense	marketing_spend	73817000.00	IDR	2025-11-30	48
1231	3	expense	office_supplies	32280000.00	IDR	2024-09-15	64
1232	3	expense	consulting	72757000.00	IDR	2025-12-16	55
1233	3	expense	software	56084000.00	IDR	2025-06-24	53
1234	3	expense	marketing_spend	32480000.00	IDR	2023-06-22	56
1235	3	revenue	licensing	198047000.00	IDR	2025-12-01	51
1236	3	expense	consulting	17256000.00	IDR	2025-12-03	56
1237	3	expense	marketing_spend	12970000.00	IDR	2024-06-13	64
1238	3	revenue	licensing	364622000.00	IDR	2023-08-15	\N
1239	3	expense	consulting	20929000.00	IDR	2023-04-08	50
1240	3	expense	travel	36009000.00	IDR	2025-07-17	47
1241	3	expense	software	64470000.00	IDR	2025-12-28	\N
1242	3	expense	software	28157000.00	IDR	2025-02-12	51
2423	1	expense	training	51846000.00	IDR	2026-02-27	\N
1243	3	expense	software	8597000.00	IDR	2025-01-09	53
1244	3	expense	software	56989000.00	IDR	2023-07-08	49
1245	3	revenue	subscription_revenue	240745000.00	IDR	2025-12-13	58
1246	3	expense	training	41612000.00	IDR	2025-10-18	55
1247	3	expense	office_supplies	55184000.00	IDR	2025-05-03	\N
1248	3	expense	software	40562000.00	IDR	2023-09-22	61
1249	3	expense	training	69089000.00	IDR	2025-07-21	53
1250	3	expense	marketing_spend	12716000.00	IDR	2025-04-16	50
1251	3	revenue	licensing	288024000.00	IDR	2023-08-30	51
1252	3	expense	consulting	24400000.00	IDR	2023-10-19	51
1253	3	expense	office_supplies	4082000.00	IDR	2024-09-16	\N
1254	3	expense	software	14810000.00	IDR	2023-09-08	47
1255	3	expense	travel	69660000.00	IDR	2025-07-15	56
1256	3	expense	office_supplies	38123000.00	IDR	2023-10-11	51
1257	3	expense	office_supplies	60982000.00	IDR	2024-10-28	51
1258	3	revenue	consulting_income	196681000.00	IDR	2024-11-25	\N
1259	3	expense	marketing_spend	71225000.00	IDR	2023-12-06	49
1260	3	expense	training	50483000.00	IDR	2023-09-11	56
1261	3	expense	travel	15556000.00	IDR	2025-12-04	48
1262	3	revenue	consulting_income	253806000.00	IDR	2024-01-04	64
1263	3	expense	consulting	62983000.00	IDR	2023-06-23	61
1264	3	expense	training	25770000.00	IDR	2023-02-17	62
1265	3	expense	software	33312000.00	IDR	2024-10-11	\N
1266	3	expense	travel	9349000.00	IDR	2024-08-07	52
1267	3	revenue	licensing	385311000.00	IDR	2023-12-13	60
1268	3	revenue	licensing	94822000.00	IDR	2025-03-09	56
1269	3	revenue	subscription_revenue	209347000.00	IDR	2023-09-05	59
1270	3	revenue	subscription_revenue	377306000.00	IDR	2025-11-07	62
1271	3	expense	office_supplies	75959000.00	IDR	2025-08-09	57
1272	3	expense	travel	38837000.00	IDR	2023-02-08	54
1273	3	expense	training	54073000.00	IDR	2023-09-15	64
1274	3	expense	office_supplies	35789000.00	IDR	2024-02-21	63
1275	3	expense	software	29990000.00	IDR	2024-05-17	\N
1276	3	expense	office_supplies	76916000.00	IDR	2023-01-03	48
1277	3	expense	training	23282000.00	IDR	2023-01-02	\N
1278	3	revenue	consulting_income	140285000.00	IDR	2024-12-20	59
1279	3	expense	software	46896000.00	IDR	2023-11-27	48
1280	3	expense	training	5781000.00	IDR	2023-10-14	50
1281	3	expense	consulting	70287000.00	IDR	2024-10-13	63
1282	3	expense	consulting	50887000.00	IDR	2025-07-16	\N
1283	3	expense	marketing_spend	78645000.00	IDR	2024-11-03	61
1284	3	revenue	subscription_revenue	324989000.00	IDR	2023-01-09	62
1285	3	expense	marketing_spend	14048000.00	IDR	2025-03-15	62
1286	3	expense	marketing_spend	52171000.00	IDR	2023-09-10	61
1287	3	expense	office_supplies	66232000.00	IDR	2023-01-18	52
1288	3	revenue	licensing	468443000.00	IDR	2023-02-10	54
1289	3	expense	marketing_spend	73728000.00	IDR	2024-09-12	49
1290	3	expense	software	18894000.00	IDR	2023-03-17	58
1291	3	expense	marketing_spend	56616000.00	IDR	2025-03-22	53
1292	3	revenue	licensing	286706000.00	IDR	2024-02-01	64
1293	3	expense	training	53840000.00	IDR	2023-05-14	52
1294	3	expense	marketing_spend	5391000.00	IDR	2025-12-07	54
1295	3	expense	consulting	15510000.00	IDR	2024-06-01	64
1296	3	expense	office_supplies	356000.00	IDR	2025-05-24	\N
1297	3	expense	marketing_spend	4339000.00	IDR	2024-10-23	\N
1298	3	expense	office_supplies	22068000.00	IDR	2025-10-11	61
1299	3	expense	travel	70727000.00	IDR	2025-05-10	55
1300	3	expense	consulting	612000.00	IDR	2024-02-03	\N
1301	3	expense	training	64652000.00	IDR	2024-04-07	\N
1302	3	expense	office_supplies	76630000.00	IDR	2024-02-08	\N
1303	3	revenue	licensing	36108000.00	IDR	2025-09-09	47
1304	3	expense	travel	47484000.00	IDR	2024-05-27	57
1305	3	revenue	consulting_income	122988000.00	IDR	2024-11-14	48
1306	3	expense	software	75495000.00	IDR	2023-07-15	61
1307	3	expense	training	10161000.00	IDR	2023-03-10	\N
1308	3	expense	marketing_spend	5389000.00	IDR	2023-04-23	61
1309	3	expense	marketing_spend	34661000.00	IDR	2023-04-17	48
1310	3	expense	office_supplies	32254000.00	IDR	2024-04-22	60
1311	3	expense	marketing_spend	49996000.00	IDR	2025-05-26	61
1312	3	expense	training	8282000.00	IDR	2025-07-18	47
1313	3	expense	training	15560000.00	IDR	2024-02-01	49
1314	3	expense	software	51062000.00	IDR	2025-09-12	60
1315	3	expense	office_supplies	15037000.00	IDR	2023-05-04	48
1316	3	revenue	consulting_income	258997000.00	IDR	2024-09-29	58
1317	3	expense	training	62085000.00	IDR	2024-12-03	56
1318	3	expense	travel	41511000.00	IDR	2023-04-28	51
1319	3	revenue	client_payment	213920000.00	IDR	2024-02-17	53
1320	3	expense	consulting	15311000.00	IDR	2024-11-09	61
1321	3	expense	training	77053000.00	IDR	2024-11-04	60
1322	3	revenue	consulting_income	438672000.00	IDR	2025-10-12	\N
1323	3	revenue	client_payment	321190000.00	IDR	2024-03-12	61
1324	3	revenue	licensing	404599000.00	IDR	2024-01-13	59
1325	3	expense	travel	29153000.00	IDR	2023-08-24	47
1326	3	revenue	consulting_income	101230000.00	IDR	2023-03-31	58
1327	3	expense	software	15986000.00	IDR	2023-12-23	55
1328	3	expense	training	19828000.00	IDR	2024-06-20	52
1329	3	expense	travel	66549000.00	IDR	2024-11-24	50
1330	3	expense	consulting	36605000.00	IDR	2023-12-17	58
1331	3	expense	training	70557000.00	IDR	2023-05-14	\N
1332	3	revenue	subscription_revenue	398475000.00	IDR	2025-02-05	59
1333	3	expense	office_supplies	78163000.00	IDR	2024-01-23	48
1334	3	expense	consulting	63209000.00	IDR	2024-07-27	48
1335	3	expense	training	77477000.00	IDR	2024-03-04	\N
1336	3	expense	office_supplies	63322000.00	IDR	2025-11-07	52
1337	3	expense	marketing_spend	60141000.00	IDR	2025-08-08	63
1338	3	revenue	licensing	265110000.00	IDR	2025-08-28	62
1339	3	expense	office_supplies	51121000.00	IDR	2024-02-29	48
1340	3	revenue	subscription_revenue	228780000.00	IDR	2024-09-18	53
1341	3	expense	office_supplies	45795000.00	IDR	2025-02-05	\N
1342	3	expense	travel	10920000.00	IDR	2025-11-28	61
1343	3	expense	training	3483000.00	IDR	2025-11-15	\N
1344	3	expense	office_supplies	36202000.00	IDR	2025-10-15	58
1345	3	expense	office_supplies	2173000.00	IDR	2025-06-23	\N
1346	3	revenue	client_payment	182751000.00	IDR	2025-11-16	63
1347	3	expense	travel	62913000.00	IDR	2023-07-21	\N
1348	3	revenue	licensing	23949000.00	IDR	2024-11-05	53
1349	3	expense	marketing_spend	65282000.00	IDR	2024-01-26	55
1350	3	expense	software	79873000.00	IDR	2024-06-18	64
1351	3	revenue	licensing	144513000.00	IDR	2025-04-10	59
1352	3	expense	marketing_spend	1149000.00	IDR	2025-11-15	\N
1353	3	expense	software	69264000.00	IDR	2025-08-29	53
1354	3	revenue	consulting_income	362643000.00	IDR	2024-10-03	49
1355	3	expense	office_supplies	61656000.00	IDR	2025-06-17	53
1356	3	expense	training	2602000.00	IDR	2023-10-12	\N
1357	3	expense	software	24585000.00	IDR	2024-12-27	62
1358	3	expense	office_supplies	34172000.00	IDR	2024-09-05	64
1359	3	expense	travel	45493000.00	IDR	2023-11-11	51
1360	3	expense	consulting	45542000.00	IDR	2025-02-19	59
1361	3	revenue	consulting_income	36536000.00	IDR	2023-08-11	62
1362	3	expense	office_supplies	51192000.00	IDR	2023-08-02	52
1363	3	expense	software	2758000.00	IDR	2025-09-27	\N
1364	3	revenue	subscription_revenue	39398000.00	IDR	2024-08-04	\N
1365	3	revenue	licensing	331487000.00	IDR	2025-01-24	48
1366	3	expense	software	26276000.00	IDR	2025-03-11	\N
1367	3	revenue	client_payment	68923000.00	IDR	2025-03-07	49
1368	3	expense	software	10569000.00	IDR	2025-08-30	60
1369	3	revenue	licensing	295809000.00	IDR	2024-07-18	61
1370	3	revenue	subscription_revenue	225637000.00	IDR	2025-12-12	54
1371	3	expense	training	70363000.00	IDR	2023-07-06	48
1372	3	expense	office_supplies	27873000.00	IDR	2025-03-11	56
1373	3	expense	software	33321000.00	IDR	2025-07-26	60
1374	3	expense	marketing_spend	14839000.00	IDR	2023-03-31	59
1375	3	revenue	subscription_revenue	140519000.00	IDR	2023-05-17	56
1376	3	expense	marketing_spend	72198000.00	IDR	2025-04-22	\N
1377	3	expense	training	9874000.00	IDR	2025-10-30	50
1378	3	expense	consulting	32926000.00	IDR	2025-11-02	53
1379	3	revenue	client_payment	41232000.00	IDR	2025-02-19	61
1380	3	expense	office_supplies	68491000.00	IDR	2024-05-28	47
1381	3	revenue	subscription_revenue	166920000.00	IDR	2025-08-02	62
1382	3	revenue	subscription_revenue	358223000.00	IDR	2024-07-25	62
1383	3	expense	software	67112000.00	IDR	2024-08-25	52
1384	3	revenue	consulting_income	88384000.00	IDR	2024-07-13	47
1385	3	revenue	licensing	93080000.00	IDR	2024-03-18	64
1386	3	expense	travel	66953000.00	IDR	2025-03-10	50
1387	3	expense	office_supplies	4383000.00	IDR	2023-01-10	\N
1388	3	revenue	consulting_income	384722000.00	IDR	2025-02-06	\N
1389	3	expense	software	7493000.00	IDR	2024-11-21	47
1390	3	expense	marketing_spend	53582000.00	IDR	2023-12-10	50
1391	3	expense	travel	33371000.00	IDR	2024-10-22	57
1392	3	expense	software	50049000.00	IDR	2025-03-20	\N
1393	3	expense	travel	18746000.00	IDR	2023-12-22	57
1394	3	revenue	licensing	10931000.00	IDR	2023-05-16	54
1395	3	expense	consulting	52066000.00	IDR	2024-03-23	49
1396	3	expense	training	40066000.00	IDR	2023-12-18	\N
1397	3	expense	travel	48069000.00	IDR	2025-03-06	\N
1398	3	expense	marketing_spend	10808000.00	IDR	2025-09-14	57
1399	3	revenue	client_payment	306224000.00	IDR	2025-11-12	59
1400	3	expense	software	40373000.00	IDR	2024-04-21	47
1401	3	revenue	client_payment	157880000.00	IDR	2023-06-12	54
1402	3	revenue	licensing	251870000.00	IDR	2024-02-23	59
1403	3	expense	software	73888000.00	IDR	2024-11-04	61
1404	3	revenue	licensing	323583000.00	IDR	2025-04-29	63
1405	3	expense	consulting	60094000.00	IDR	2024-12-02	57
1406	3	revenue	client_payment	453783000.00	IDR	2024-03-31	54
1407	3	expense	office_supplies	41813000.00	IDR	2023-05-13	47
1408	3	expense	travel	76302000.00	IDR	2024-02-23	51
1409	3	revenue	subscription_revenue	298352000.00	IDR	2024-04-28	53
1410	3	expense	office_supplies	58054000.00	IDR	2024-05-16	53
1411	3	expense	training	20068000.00	IDR	2024-02-17	61
1412	3	expense	office_supplies	6585000.00	IDR	2025-03-26	\N
1413	3	expense	office_supplies	35422000.00	IDR	2023-11-16	60
1414	3	expense	office_supplies	1781000.00	IDR	2025-02-20	\N
1415	3	expense	travel	60757000.00	IDR	2023-11-09	\N
1416	3	expense	software	20732000.00	IDR	2024-08-03	61
1417	3	expense	training	38571000.00	IDR	2024-02-05	62
1418	3	revenue	subscription_revenue	7069000.00	IDR	2025-02-05	\N
1419	3	expense	office_supplies	75235000.00	IDR	2025-02-03	\N
1420	3	expense	consulting	51356000.00	IDR	2023-03-21	60
1421	3	expense	travel	30909000.00	IDR	2025-06-12	53
1422	3	expense	marketing_spend	28017000.00	IDR	2023-04-29	58
1423	3	expense	office_supplies	58906000.00	IDR	2025-01-10	48
1424	3	expense	marketing_spend	2455000.00	IDR	2023-10-30	\N
1425	3	expense	office_supplies	75552000.00	IDR	2023-11-27	54
1426	3	revenue	client_payment	323977000.00	IDR	2025-03-25	\N
1427	3	expense	travel	41579000.00	IDR	2023-12-06	60
1428	3	expense	consulting	55409000.00	IDR	2025-02-22	64
1429	3	expense	marketing_spend	33046000.00	IDR	2023-07-02	\N
1430	3	revenue	licensing	408043000.00	IDR	2025-03-26	53
1431	3	expense	travel	78965000.00	IDR	2023-07-18	47
1432	3	revenue	consulting_income	264856000.00	IDR	2023-12-16	60
1433	3	revenue	subscription_revenue	353503000.00	IDR	2025-10-26	52
1434	3	expense	office_supplies	45454000.00	IDR	2023-05-01	53
1435	3	expense	software	20896000.00	IDR	2025-04-17	\N
1436	3	expense	training	8914000.00	IDR	2024-08-23	49
1437	3	revenue	client_payment	141997000.00	IDR	2025-09-05	54
1438	3	expense	travel	959000.00	IDR	2024-06-28	\N
1439	3	expense	travel	53293000.00	IDR	2023-07-18	48
1440	3	revenue	client_payment	190955000.00	IDR	2025-09-22	55
1441	3	expense	consulting	48429000.00	IDR	2024-10-07	57
1442	3	expense	consulting	53273000.00	IDR	2024-12-30	48
1443	3	expense	travel	446000.00	IDR	2025-04-02	\N
1444	3	expense	software	2249000.00	IDR	2023-09-09	\N
1445	3	expense	consulting	76095000.00	IDR	2025-01-24	54
1446	3	expense	marketing_spend	52778000.00	IDR	2024-01-20	60
1447	3	revenue	licensing	13232000.00	IDR	2024-10-28	48
1448	3	expense	software	48620000.00	IDR	2024-12-14	49
1449	3	expense	office_supplies	78952000.00	IDR	2023-07-25	\N
1450	3	expense	consulting	48652000.00	IDR	2025-10-30	63
1451	3	revenue	consulting_income	399426000.00	IDR	2025-08-14	64
1452	3	revenue	consulting_income	477750000.00	IDR	2024-05-08	64
1453	3	revenue	subscription_revenue	377860000.00	IDR	2023-08-05	49
1454	3	expense	marketing_spend	2532000.00	IDR	2024-10-30	\N
1455	3	expense	consulting	17786000.00	IDR	2023-09-10	62
1456	3	expense	training	50757000.00	IDR	2024-04-03	57
1457	3	expense	training	5360000.00	IDR	2025-06-13	59
1458	3	expense	software	20876000.00	IDR	2023-07-02	50
1459	3	expense	training	74989000.00	IDR	2025-01-23	50
1460	3	revenue	licensing	477264000.00	IDR	2024-09-28	47
1461	3	revenue	subscription_revenue	424324000.00	IDR	2024-10-16	\N
1462	3	expense	marketing_spend	74727000.00	IDR	2023-08-07	54
1463	3	expense	training	68218000.00	IDR	2024-03-24	56
1464	3	expense	office_supplies	11965000.00	IDR	2024-10-17	48
1465	3	expense	marketing_spend	10052000.00	IDR	2025-09-06	\N
1466	3	expense	software	39703000.00	IDR	2023-05-01	59
1467	3	expense	consulting	12386000.00	IDR	2023-04-18	54
1468	3	expense	software	68571000.00	IDR	2023-11-23	56
1469	3	expense	training	31504000.00	IDR	2024-12-14	62
1470	3	expense	office_supplies	5931000.00	IDR	2024-02-04	56
1471	3	expense	training	31623000.00	IDR	2024-09-14	48
1472	3	expense	software	46257000.00	IDR	2024-08-19	62
1473	3	expense	software	17607000.00	IDR	2025-01-11	47
1474	3	expense	training	8335000.00	IDR	2025-02-10	51
1475	3	expense	office_supplies	54420000.00	IDR	2023-07-16	48
1476	3	expense	office_supplies	14535000.00	IDR	2024-11-24	63
1477	3	expense	software	50232000.00	IDR	2023-09-01	48
1478	3	revenue	consulting_income	154831000.00	IDR	2025-02-07	52
1479	3	expense	marketing_spend	52750000.00	IDR	2024-07-17	59
1480	3	expense	office_supplies	29512000.00	IDR	2023-09-07	49
1481	3	expense	marketing_spend	72697000.00	IDR	2024-07-14	62
1482	3	expense	travel	63589000.00	IDR	2025-06-07	62
1483	3	expense	software	8135000.00	IDR	2024-01-14	64
1484	3	expense	marketing_spend	1776000.00	IDR	2025-12-21	\N
1485	3	expense	training	67004000.00	IDR	2024-02-29	50
1486	3	expense	travel	14617000.00	IDR	2023-01-11	52
1487	3	expense	consulting	10019000.00	IDR	2023-11-27	53
1488	3	revenue	licensing	426468000.00	IDR	2025-11-02	50
1489	3	expense	training	13894000.00	IDR	2023-01-01	\N
1490	3	revenue	client_payment	473376000.00	IDR	2025-12-29	56
1491	3	expense	training	39337000.00	IDR	2025-11-11	58
1492	3	revenue	client_payment	332995000.00	IDR	2024-01-21	48
1493	3	revenue	subscription_revenue	478924000.00	IDR	2025-01-05	53
1494	3	expense	marketing_spend	49861000.00	IDR	2024-06-17	55
1495	3	expense	software	32125000.00	IDR	2025-05-21	55
1496	3	expense	software	42965000.00	IDR	2024-01-30	55
1497	3	expense	training	52654000.00	IDR	2025-05-09	52
1498	3	expense	consulting	79397000.00	IDR	2024-05-21	47
1499	4	expense	training	8977000.00	IDR	2024-11-05	67
1500	4	expense	consulting	72758000.00	IDR	2024-04-07	69
1501	4	expense	travel	30297000.00	IDR	2025-02-14	\N
1502	4	expense	travel	14223000.00	IDR	2025-09-29	74
1503	4	revenue	licensing	351725000.00	IDR	2024-07-09	\N
1504	4	expense	travel	13826000.00	IDR	2025-03-08	\N
1505	4	revenue	consulting_income	241047000.00	IDR	2025-11-17	65
1506	4	expense	marketing_spend	10284000.00	IDR	2023-04-19	73
1507	4	expense	marketing_spend	77965000.00	IDR	2025-05-06	72
1508	4	expense	software	35229000.00	IDR	2025-10-25	79
1509	4	expense	office_supplies	41743000.00	IDR	2024-09-17	72
1510	4	expense	travel	75807000.00	IDR	2023-07-04	75
1511	4	expense	travel	58450000.00	IDR	2023-12-05	\N
1512	4	expense	travel	59524000.00	IDR	2023-01-22	80
1513	4	expense	office_supplies	54227000.00	IDR	2023-10-07	\N
1514	4	expense	training	54873000.00	IDR	2023-09-13	82
1515	4	expense	training	15377000.00	IDR	2025-05-20	65
1516	4	expense	marketing_spend	27736000.00	IDR	2025-12-17	\N
1517	4	expense	travel	48668000.00	IDR	2025-12-08	\N
1518	4	expense	software	6195000.00	IDR	2024-12-24	81
1519	4	expense	office_supplies	39742000.00	IDR	2024-11-23	68
1520	4	expense	software	66572000.00	IDR	2023-08-30	\N
1521	4	expense	office_supplies	23625000.00	IDR	2025-03-17	85
1522	4	revenue	licensing	464909000.00	IDR	2025-11-21	\N
1523	4	expense	travel	74846000.00	IDR	2025-09-26	\N
1524	4	revenue	client_payment	309687000.00	IDR	2023-08-08	76
1525	4	revenue	subscription_revenue	204024000.00	IDR	2025-10-04	78
1526	4	revenue	subscription_revenue	208306000.00	IDR	2023-01-15	\N
1527	4	revenue	licensing	116917000.00	IDR	2025-01-16	74
1528	4	expense	software	43007000.00	IDR	2025-06-18	79
1529	4	revenue	licensing	374810000.00	IDR	2024-02-11	87
1530	4	revenue	licensing	24927000.00	IDR	2023-03-06	75
1531	4	revenue	subscription_revenue	474446000.00	IDR	2024-06-28	\N
1532	4	revenue	consulting_income	277311000.00	IDR	2023-09-18	87
1533	4	expense	office_supplies	40248000.00	IDR	2025-03-07	\N
1534	4	revenue	client_payment	397393000.00	IDR	2025-10-21	76
1535	4	revenue	subscription_revenue	30760000.00	IDR	2023-01-17	78
1536	4	expense	consulting	22721000.00	IDR	2024-05-22	78
1537	4	expense	marketing_spend	40997000.00	IDR	2024-06-23	68
1538	4	expense	software	53373000.00	IDR	2023-07-31	80
1539	4	expense	training	48966000.00	IDR	2023-11-01	83
1540	4	revenue	subscription_revenue	203635000.00	IDR	2023-10-27	71
1541	4	expense	training	16132000.00	IDR	2025-02-17	\N
1542	4	expense	consulting	56073000.00	IDR	2024-03-30	\N
1543	4	expense	office_supplies	5096000.00	IDR	2024-09-15	66
1544	4	revenue	licensing	143875000.00	IDR	2024-05-20	78
1545	4	expense	travel	14704000.00	IDR	2024-10-20	86
1546	4	revenue	consulting_income	143679000.00	IDR	2024-01-14	78
1547	4	expense	office_supplies	29214000.00	IDR	2023-01-28	68
1548	4	expense	software	26631000.00	IDR	2025-12-19	76
1549	4	expense	software	52090000.00	IDR	2023-06-28	77
1550	4	expense	software	50439000.00	IDR	2024-01-26	66
1551	4	revenue	consulting_income	463123000.00	IDR	2024-12-03	82
1552	4	expense	office_supplies	79174000.00	IDR	2023-03-31	69
1553	4	revenue	consulting_income	277495000.00	IDR	2024-12-12	82
1554	4	expense	office_supplies	50463000.00	IDR	2023-05-19	78
1555	4	expense	training	74520000.00	IDR	2023-12-08	65
1556	4	expense	marketing_spend	77405000.00	IDR	2023-05-05	83
1557	4	expense	marketing_spend	15377000.00	IDR	2025-12-26	80
1558	4	expense	travel	13408000.00	IDR	2025-03-10	77
1559	4	expense	consulting	16713000.00	IDR	2024-03-22	83
1560	4	expense	travel	70357000.00	IDR	2025-10-28	79
1561	4	expense	training	20855000.00	IDR	2024-08-29	\N
1562	4	expense	training	9704000.00	IDR	2024-05-02	82
1563	4	expense	marketing_spend	12022000.00	IDR	2023-09-30	\N
1564	4	expense	travel	51465000.00	IDR	2025-12-30	71
1565	4	revenue	licensing	318178000.00	IDR	2024-10-26	\N
1566	4	revenue	licensing	362429000.00	IDR	2024-08-26	84
1567	4	expense	travel	50151000.00	IDR	2024-03-25	76
1568	4	expense	consulting	14303000.00	IDR	2023-08-06	\N
1569	4	expense	marketing_spend	30682000.00	IDR	2024-02-27	85
1570	4	expense	software	26076000.00	IDR	2025-03-20	85
1571	4	revenue	subscription_revenue	366257000.00	IDR	2025-09-08	69
1572	4	revenue	subscription_revenue	232398000.00	IDR	2024-01-22	70
1573	4	expense	marketing_spend	14596000.00	IDR	2023-11-30	74
1574	4	expense	office_supplies	55052000.00	IDR	2023-05-28	69
1575	4	expense	office_supplies	72749000.00	IDR	2023-07-25	\N
1576	4	expense	software	58196000.00	IDR	2023-07-24	84
1577	4	expense	travel	8981000.00	IDR	2023-03-31	85
1578	4	revenue	client_payment	137490000.00	IDR	2023-01-28	\N
1579	4	expense	travel	76618000.00	IDR	2023-06-24	75
1580	4	revenue	consulting_income	381038000.00	IDR	2023-12-01	\N
1581	4	expense	office_supplies	12530000.00	IDR	2024-07-01	87
1582	4	expense	travel	1892000.00	IDR	2023-04-02	\N
1583	4	revenue	licensing	55770000.00	IDR	2025-04-30	\N
1584	4	revenue	subscription_revenue	16880000.00	IDR	2024-12-24	69
1585	4	expense	software	73751000.00	IDR	2023-08-19	86
1586	4	expense	travel	18117000.00	IDR	2024-07-31	\N
1587	4	expense	training	26831000.00	IDR	2023-03-30	67
1588	4	expense	software	34405000.00	IDR	2025-05-20	70
1589	4	revenue	licensing	314255000.00	IDR	2024-07-09	68
1590	4	expense	marketing_spend	29655000.00	IDR	2023-06-06	87
1591	4	expense	software	62267000.00	IDR	2025-03-10	69
1592	4	expense	office_supplies	65209000.00	IDR	2024-07-24	78
1593	4	revenue	licensing	497412000.00	IDR	2024-12-23	77
1594	4	expense	office_supplies	38607000.00	IDR	2024-11-13	\N
1595	4	revenue	subscription_revenue	194677000.00	IDR	2025-12-29	82
1596	4	expense	training	65748000.00	IDR	2025-05-13	83
1597	4	expense	marketing_spend	64941000.00	IDR	2024-04-26	67
1598	4	expense	software	79514000.00	IDR	2025-08-28	82
1599	4	expense	travel	4954000.00	IDR	2024-12-16	\N
1600	4	expense	software	23717000.00	IDR	2025-05-12	82
1601	4	revenue	subscription_revenue	32654000.00	IDR	2023-10-21	87
1602	4	expense	travel	55751000.00	IDR	2023-08-06	66
1603	4	expense	travel	38251000.00	IDR	2023-03-03	70
1604	4	revenue	subscription_revenue	44102000.00	IDR	2025-05-02	83
1605	4	revenue	subscription_revenue	237534000.00	IDR	2024-09-05	81
1606	4	expense	marketing_spend	27119000.00	IDR	2023-01-28	87
1607	4	expense	software	4988000.00	IDR	2023-03-07	\N
1608	4	expense	software	40363000.00	IDR	2025-07-19	78
1609	4	expense	consulting	73548000.00	IDR	2024-04-10	87
1610	4	expense	software	21892000.00	IDR	2023-09-14	77
1611	4	expense	office_supplies	49600000.00	IDR	2023-06-08	70
1612	4	expense	office_supplies	38298000.00	IDR	2025-02-18	77
1613	4	revenue	licensing	325090000.00	IDR	2023-08-02	68
1614	4	revenue	licensing	18884000.00	IDR	2023-08-07	82
1615	4	revenue	client_payment	379478000.00	IDR	2024-02-18	82
1616	4	expense	travel	19379000.00	IDR	2023-04-02	83
1617	4	expense	office_supplies	3845000.00	IDR	2024-10-06	\N
1618	4	revenue	licensing	9197000.00	IDR	2025-03-26	74
1619	4	expense	consulting	60197000.00	IDR	2023-07-19	69
1620	4	expense	marketing_spend	40386000.00	IDR	2023-02-18	69
1621	4	expense	office_supplies	38261000.00	IDR	2023-03-18	\N
1622	4	expense	software	54653000.00	IDR	2023-07-11	85
1623	4	expense	software	70775000.00	IDR	2023-10-16	85
1624	4	expense	software	79475000.00	IDR	2025-12-07	84
1625	4	expense	consulting	35909000.00	IDR	2025-01-07	74
1626	4	expense	office_supplies	3393000.00	IDR	2025-03-04	\N
1627	4	revenue	client_payment	479218000.00	IDR	2023-07-19	80
1628	4	expense	software	61352000.00	IDR	2025-10-18	67
1629	4	revenue	licensing	89010000.00	IDR	2024-07-27	67
1630	4	expense	consulting	7320000.00	IDR	2024-06-12	79
1631	4	expense	consulting	61099000.00	IDR	2023-09-11	69
1632	4	expense	office_supplies	3359000.00	IDR	2024-08-10	\N
1633	4	expense	training	73388000.00	IDR	2025-11-15	76
1634	4	expense	consulting	30020000.00	IDR	2025-07-10	81
1635	4	expense	marketing_spend	3606000.00	IDR	2023-04-27	\N
1636	4	expense	software	56040000.00	IDR	2023-08-04	69
1637	4	expense	software	45697000.00	IDR	2024-04-01	\N
1638	4	expense	office_supplies	53598000.00	IDR	2025-12-31	79
1639	4	expense	office_supplies	8908000.00	IDR	2025-03-23	68
1640	4	expense	software	32241000.00	IDR	2025-09-22	75
1641	4	revenue	consulting_income	61592000.00	IDR	2023-11-15	82
1642	4	expense	software	51289000.00	IDR	2025-02-17	66
1643	4	revenue	licensing	395832000.00	IDR	2024-03-13	\N
1644	4	revenue	client_payment	476559000.00	IDR	2024-05-31	73
1645	4	expense	travel	11511000.00	IDR	2024-09-02	67
1646	4	expense	office_supplies	69729000.00	IDR	2024-06-15	86
1647	4	revenue	client_payment	50758000.00	IDR	2024-12-01	\N
1648	4	expense	consulting	13330000.00	IDR	2025-09-13	78
1649	4	expense	marketing_spend	62752000.00	IDR	2025-06-13	\N
1650	4	expense	marketing_spend	45711000.00	IDR	2024-02-11	82
1651	4	revenue	subscription_revenue	165248000.00	IDR	2024-10-10	\N
1652	4	revenue	consulting_income	467241000.00	IDR	2023-08-21	75
1653	4	expense	marketing_spend	32630000.00	IDR	2025-07-11	65
1654	4	expense	software	50817000.00	IDR	2023-07-19	83
1655	4	revenue	subscription_revenue	212987000.00	IDR	2025-02-12	70
1656	4	revenue	subscription_revenue	476427000.00	IDR	2023-01-30	\N
1657	4	expense	consulting	1492000.00	IDR	2024-09-20	\N
1658	4	expense	travel	56006000.00	IDR	2025-04-27	79
1659	4	expense	consulting	66289000.00	IDR	2023-08-21	75
1660	4	expense	office_supplies	34385000.00	IDR	2023-11-30	84
1661	4	expense	office_supplies	22945000.00	IDR	2025-06-14	86
1662	4	expense	marketing_spend	49706000.00	IDR	2023-07-23	\N
1663	4	expense	travel	7353000.00	IDR	2023-08-01	78
1664	4	expense	training	74193000.00	IDR	2025-10-27	79
1665	4	expense	travel	53483000.00	IDR	2024-03-09	\N
1666	4	revenue	consulting_income	278036000.00	IDR	2023-09-12	80
1667	4	expense	office_supplies	33152000.00	IDR	2025-03-21	87
1668	4	revenue	licensing	392187000.00	IDR	2024-06-25	73
1669	4	expense	office_supplies	53929000.00	IDR	2023-03-08	78
1670	4	revenue	subscription_revenue	396303000.00	IDR	2024-10-12	81
1671	4	expense	training	79428000.00	IDR	2024-01-30	77
1672	4	expense	office_supplies	66318000.00	IDR	2025-05-28	83
1673	4	revenue	consulting_income	488791000.00	IDR	2025-11-25	75
1674	4	revenue	subscription_revenue	54291000.00	IDR	2023-08-31	81
1675	4	expense	office_supplies	67474000.00	IDR	2023-11-22	73
1676	4	expense	software	7642000.00	IDR	2023-11-10	65
1677	4	revenue	client_payment	288038000.00	IDR	2025-07-18	69
1678	4	expense	consulting	15087000.00	IDR	2024-08-31	72
1679	4	revenue	subscription_revenue	364525000.00	IDR	2024-06-17	77
1680	4	expense	consulting	6820000.00	IDR	2023-07-31	65
1681	4	revenue	client_payment	58003000.00	IDR	2023-07-10	70
1682	4	revenue	licensing	456796000.00	IDR	2025-10-02	68
1683	4	expense	office_supplies	6071000.00	IDR	2023-06-06	\N
1684	4	revenue	consulting_income	190751000.00	IDR	2023-11-26	79
1685	4	revenue	client_payment	452301000.00	IDR	2023-03-06	85
1686	4	revenue	licensing	496901000.00	IDR	2023-01-11	84
1687	4	revenue	licensing	463659000.00	IDR	2023-02-17	65
1688	4	expense	software	17461000.00	IDR	2023-03-02	71
1689	4	expense	software	6859000.00	IDR	2024-07-02	69
1690	4	expense	software	76268000.00	IDR	2024-08-25	82
1691	4	expense	office_supplies	34998000.00	IDR	2024-01-31	\N
1692	4	expense	software	55027000.00	IDR	2024-07-29	\N
1693	4	expense	travel	46775000.00	IDR	2023-12-06	74
1694	4	expense	marketing_spend	39129000.00	IDR	2025-05-17	\N
1695	4	expense	consulting	65308000.00	IDR	2025-02-23	84
1696	4	expense	training	28363000.00	IDR	2023-05-12	\N
1697	4	expense	travel	76656000.00	IDR	2024-08-24	78
1698	4	expense	marketing_spend	76040000.00	IDR	2023-03-03	77
1699	4	revenue	licensing	217546000.00	IDR	2023-05-29	72
1700	4	revenue	licensing	189122000.00	IDR	2023-01-20	68
1701	4	expense	travel	57401000.00	IDR	2024-10-20	83
1702	4	expense	training	5486000.00	IDR	2025-12-15	71
1703	4	revenue	licensing	359551000.00	IDR	2023-06-03	\N
1704	4	expense	marketing_spend	33856000.00	IDR	2024-10-17	75
1705	4	revenue	client_payment	402349000.00	IDR	2025-05-12	73
1706	4	revenue	consulting_income	89714000.00	IDR	2024-04-29	77
1707	4	expense	consulting	1623000.00	IDR	2023-01-10	\N
1708	4	expense	consulting	10658000.00	IDR	2023-03-17	\N
1709	4	expense	training	3322000.00	IDR	2023-02-03	\N
1710	4	revenue	client_payment	415776000.00	IDR	2024-07-16	74
1711	4	expense	consulting	32147000.00	IDR	2025-10-08	75
1712	4	expense	office_supplies	24016000.00	IDR	2025-10-07	\N
1713	4	expense	travel	67477000.00	IDR	2023-07-30	\N
1714	4	revenue	client_payment	413601000.00	IDR	2025-06-11	75
1715	4	revenue	client_payment	99624000.00	IDR	2025-01-25	\N
1716	4	expense	training	79167000.00	IDR	2023-04-18	\N
1717	4	expense	travel	9042000.00	IDR	2023-06-03	\N
1718	4	expense	marketing_spend	49098000.00	IDR	2023-12-15	73
1719	4	expense	training	36963000.00	IDR	2025-04-26	69
1720	4	expense	marketing_spend	9965000.00	IDR	2025-09-05	83
1721	4	expense	consulting	25889000.00	IDR	2023-07-08	72
1722	4	expense	consulting	56968000.00	IDR	2024-02-26	72
1723	4	expense	travel	77747000.00	IDR	2024-03-18	65
1724	4	expense	office_supplies	15196000.00	IDR	2025-12-16	71
1725	4	expense	consulting	60887000.00	IDR	2023-11-12	79
1726	4	expense	travel	73147000.00	IDR	2025-02-28	76
1727	4	expense	training	41174000.00	IDR	2023-05-21	71
1728	4	expense	software	54964000.00	IDR	2023-07-29	\N
1729	4	revenue	client_payment	373788000.00	IDR	2024-01-19	79
1730	4	expense	office_supplies	53018000.00	IDR	2023-08-31	73
1731	4	expense	travel	28483000.00	IDR	2025-10-25	77
1732	4	expense	consulting	4442000.00	IDR	2024-07-12	\N
1733	4	expense	travel	51960000.00	IDR	2024-02-02	78
1734	4	expense	office_supplies	14296000.00	IDR	2025-10-07	84
1735	4	expense	travel	54557000.00	IDR	2024-03-25	68
1736	4	revenue	client_payment	289739000.00	IDR	2023-07-26	82
1737	4	expense	training	56021000.00	IDR	2023-07-27	77
1738	4	revenue	licensing	250110000.00	IDR	2024-12-12	71
1739	4	expense	marketing_spend	47786000.00	IDR	2024-01-15	68
1740	4	expense	marketing_spend	49845000.00	IDR	2024-05-03	87
1741	4	revenue	client_payment	87489000.00	IDR	2023-10-18	79
1742	4	expense	marketing_spend	38073000.00	IDR	2024-06-24	70
1743	4	expense	software	54400000.00	IDR	2024-12-22	\N
1744	4	expense	training	280000.00	IDR	2024-05-21	\N
1745	4	expense	travel	65550000.00	IDR	2024-04-12	74
1746	4	expense	software	60448000.00	IDR	2024-09-15	68
1747	4	expense	consulting	36319000.00	IDR	2024-06-11	82
1748	4	expense	consulting	29270000.00	IDR	2024-09-08	76
1749	4	expense	training	62007000.00	IDR	2025-09-18	\N
1750	4	revenue	client_payment	78211000.00	IDR	2023-10-18	72
1751	4	expense	travel	19701000.00	IDR	2025-01-06	78
1752	4	revenue	client_payment	100952000.00	IDR	2023-08-10	\N
1753	4	expense	marketing_spend	54368000.00	IDR	2025-07-09	\N
1754	4	expense	training	14161000.00	IDR	2024-12-15	\N
1755	4	expense	office_supplies	47214000.00	IDR	2024-07-19	\N
1756	4	expense	travel	46445000.00	IDR	2023-09-09	84
1757	4	expense	office_supplies	45420000.00	IDR	2024-08-13	76
1758	4	revenue	client_payment	251969000.00	IDR	2023-11-04	79
1759	4	expense	consulting	49979000.00	IDR	2025-09-24	74
1760	4	expense	consulting	1444000.00	IDR	2023-03-25	\N
1761	4	revenue	client_payment	31331000.00	IDR	2024-12-22	78
1762	4	expense	travel	4182000.00	IDR	2023-10-10	\N
1763	4	expense	consulting	62864000.00	IDR	2023-11-14	82
1764	4	expense	marketing_spend	21799000.00	IDR	2024-02-07	\N
1765	4	expense	travel	23406000.00	IDR	2024-05-24	76
1766	4	expense	marketing_spend	31022000.00	IDR	2024-06-19	68
1767	4	expense	training	24997000.00	IDR	2024-10-22	86
1768	4	expense	software	54729000.00	IDR	2025-05-02	69
1769	4	expense	consulting	24539000.00	IDR	2025-08-02	85
1770	4	expense	office_supplies	62636000.00	IDR	2023-10-11	68
1771	4	expense	marketing_spend	25198000.00	IDR	2025-01-02	\N
1772	4	expense	office_supplies	37431000.00	IDR	2025-08-02	\N
1773	4	revenue	client_payment	478958000.00	IDR	2024-09-11	69
1774	4	expense	training	41074000.00	IDR	2024-08-23	82
1775	4	revenue	consulting_income	67338000.00	IDR	2025-11-26	79
1776	4	expense	travel	6956000.00	IDR	2023-08-08	85
1777	4	expense	travel	65791000.00	IDR	2024-11-09	87
1778	4	expense	travel	59290000.00	IDR	2023-04-19	87
1779	4	expense	training	11703000.00	IDR	2023-10-07	80
1780	4	revenue	subscription_revenue	153942000.00	IDR	2025-09-20	65
1781	4	expense	software	9354000.00	IDR	2023-09-05	84
1782	4	expense	software	16503000.00	IDR	2025-06-27	81
1783	4	expense	travel	24134000.00	IDR	2024-04-26	70
1784	4	expense	training	20970000.00	IDR	2023-09-10	79
1785	4	expense	marketing_spend	1928000.00	IDR	2023-10-18	\N
1786	4	expense	marketing_spend	19406000.00	IDR	2024-02-15	87
1787	4	expense	consulting	23298000.00	IDR	2025-10-06	83
1788	4	expense	consulting	31417000.00	IDR	2025-08-08	68
1789	4	expense	office_supplies	12024000.00	IDR	2025-03-08	68
1790	4	revenue	licensing	21871000.00	IDR	2025-06-29	86
1791	4	revenue	licensing	481584000.00	IDR	2024-07-21	79
1792	4	revenue	subscription_revenue	182085000.00	IDR	2025-10-27	\N
1793	4	revenue	consulting_income	258957000.00	IDR	2024-12-21	69
1794	4	expense	training	27275000.00	IDR	2024-07-24	69
1795	4	expense	marketing_spend	24374000.00	IDR	2025-09-17	85
1796	4	expense	office_supplies	48546000.00	IDR	2025-11-04	87
1797	4	expense	training	20886000.00	IDR	2024-12-13	83
1798	4	expense	office_supplies	5592000.00	IDR	2024-04-19	70
1799	4	revenue	client_payment	252220000.00	IDR	2024-04-19	75
1800	4	expense	marketing_spend	63689000.00	IDR	2025-02-25	70
1801	4	expense	office_supplies	73806000.00	IDR	2023-08-23	73
1802	4	revenue	client_payment	223557000.00	IDR	2023-03-02	85
1803	4	expense	consulting	8791000.00	IDR	2024-02-14	69
1804	4	revenue	consulting_income	221570000.00	IDR	2023-11-28	71
1805	4	expense	training	64732000.00	IDR	2023-02-19	83
1806	4	expense	marketing_spend	7877000.00	IDR	2023-01-11	69
1807	4	expense	office_supplies	45550000.00	IDR	2024-11-28	\N
1808	4	revenue	consulting_income	99118000.00	IDR	2025-10-22	80
1809	4	expense	training	72001000.00	IDR	2023-05-18	\N
1810	4	expense	marketing_spend	30214000.00	IDR	2023-09-18	67
1811	4	expense	consulting	8253000.00	IDR	2024-11-08	66
1812	4	revenue	licensing	461525000.00	IDR	2025-01-02	87
1813	4	revenue	subscription_revenue	484217000.00	IDR	2024-05-09	83
1814	4	expense	training	40104000.00	IDR	2023-08-16	66
1815	4	expense	consulting	52328000.00	IDR	2024-06-18	78
1816	4	revenue	client_payment	73948000.00	IDR	2023-05-08	75
1817	4	revenue	client_payment	403803000.00	IDR	2023-03-14	84
1818	4	expense	travel	76003000.00	IDR	2023-06-15	84
1819	4	expense	office_supplies	75739000.00	IDR	2023-08-02	66
1820	4	revenue	subscription_revenue	326917000.00	IDR	2024-04-11	74
1821	4	revenue	client_payment	18045000.00	IDR	2025-12-30	71
1822	4	expense	office_supplies	54619000.00	IDR	2025-09-14	82
1823	4	revenue	consulting_income	349243000.00	IDR	2023-10-10	78
1824	4	revenue	client_payment	449088000.00	IDR	2025-01-23	\N
1825	4	expense	consulting	35035000.00	IDR	2023-07-08	72
1826	4	expense	software	33163000.00	IDR	2023-04-04	82
1827	4	expense	travel	69886000.00	IDR	2023-06-06	66
1828	4	revenue	consulting_income	94394000.00	IDR	2024-05-15	76
1829	4	expense	software	48569000.00	IDR	2023-06-07	68
1830	4	revenue	subscription_revenue	249990000.00	IDR	2024-03-27	76
1831	4	expense	consulting	75326000.00	IDR	2024-05-15	74
1832	4	expense	consulting	25645000.00	IDR	2023-04-21	68
1833	4	expense	office_supplies	56499000.00	IDR	2023-06-10	73
1834	4	revenue	subscription_revenue	421506000.00	IDR	2024-03-07	74
1835	4	revenue	subscription_revenue	22754000.00	IDR	2025-07-18	79
1836	4	expense	travel	40013000.00	IDR	2025-02-25	73
1837	4	expense	travel	4966000.00	IDR	2025-02-25	\N
1838	4	expense	office_supplies	30896000.00	IDR	2025-02-15	71
1839	4	revenue	consulting_income	268584000.00	IDR	2024-12-13	66
1840	4	expense	training	60407000.00	IDR	2024-03-19	73
1841	4	expense	consulting	58118000.00	IDR	2023-04-27	78
1842	4	expense	training	31171000.00	IDR	2024-08-11	86
1843	4	expense	training	37188000.00	IDR	2025-11-28	83
1844	4	expense	office_supplies	37493000.00	IDR	2024-05-02	\N
1845	4	revenue	client_payment	143947000.00	IDR	2023-06-25	73
1846	4	expense	training	23807000.00	IDR	2024-07-15	66
1847	4	expense	marketing_spend	20191000.00	IDR	2023-01-26	84
1848	4	revenue	licensing	418820000.00	IDR	2025-08-05	79
1849	4	revenue	client_payment	235888000.00	IDR	2025-09-10	\N
1850	4	expense	training	17584000.00	IDR	2024-07-20	67
1851	4	expense	training	25259000.00	IDR	2024-06-12	70
1852	4	expense	consulting	20911000.00	IDR	2023-12-24	72
1853	4	revenue	client_payment	120173000.00	IDR	2025-11-03	70
1854	4	expense	training	25523000.00	IDR	2023-05-05	72
1855	4	expense	consulting	78028000.00	IDR	2023-04-02	76
1856	4	expense	consulting	8911000.00	IDR	2025-11-12	68
1857	4	revenue	subscription_revenue	166266000.00	IDR	2025-05-01	86
1858	4	revenue	consulting_income	438547000.00	IDR	2025-01-07	75
1859	4	expense	office_supplies	71812000.00	IDR	2023-03-05	74
1860	4	revenue	client_payment	148982000.00	IDR	2023-02-22	83
1861	4	revenue	subscription_revenue	404977000.00	IDR	2024-12-05	81
1862	4	expense	office_supplies	66492000.00	IDR	2025-02-19	69
1863	4	expense	marketing_spend	6460000.00	IDR	2025-10-28	72
1864	4	expense	marketing_spend	43949000.00	IDR	2025-12-16	68
1865	4	expense	training	37892000.00	IDR	2024-10-11	79
1866	4	expense	training	23587000.00	IDR	2025-01-11	72
1867	4	revenue	licensing	375353000.00	IDR	2025-06-30	72
1868	4	expense	office_supplies	29078000.00	IDR	2023-06-06	81
1869	4	expense	marketing_spend	38836000.00	IDR	2024-04-15	78
1870	4	expense	software	74072000.00	IDR	2023-10-10	78
1871	4	expense	consulting	27457000.00	IDR	2025-05-12	78
1872	4	expense	software	46166000.00	IDR	2024-01-04	71
1873	4	expense	travel	13508000.00	IDR	2025-08-20	82
1874	4	expense	software	69583000.00	IDR	2023-12-08	65
1875	4	expense	software	41289000.00	IDR	2025-05-14	77
1876	4	expense	office_supplies	55815000.00	IDR	2023-09-01	74
1877	4	expense	consulting	47400000.00	IDR	2023-06-01	66
1878	4	expense	consulting	76004000.00	IDR	2025-07-10	\N
1879	4	expense	office_supplies	23285000.00	IDR	2024-01-11	69
1880	4	expense	training	73324000.00	IDR	2023-06-21	\N
1881	4	revenue	client_payment	298809000.00	IDR	2025-07-17	85
1882	4	expense	office_supplies	14302000.00	IDR	2023-07-18	73
1883	4	revenue	consulting_income	173853000.00	IDR	2025-11-06	81
1884	4	expense	office_supplies	22964000.00	IDR	2023-10-21	70
1885	4	revenue	subscription_revenue	218116000.00	IDR	2024-10-05	84
1886	4	revenue	licensing	86968000.00	IDR	2025-06-17	80
1887	4	revenue	subscription_revenue	147797000.00	IDR	2023-08-06	\N
1888	4	expense	marketing_spend	22435000.00	IDR	2025-11-07	82
1889	4	expense	travel	47952000.00	IDR	2024-02-04	82
1890	4	revenue	client_payment	187923000.00	IDR	2025-05-23	83
1891	4	expense	training	10269000.00	IDR	2023-09-03	68
1892	4	expense	office_supplies	39562000.00	IDR	2024-07-24	69
1893	4	expense	travel	77481000.00	IDR	2023-06-02	72
1894	4	expense	training	26960000.00	IDR	2023-06-01	81
1895	4	expense	consulting	71403000.00	IDR	2025-12-03	68
1896	4	expense	training	52958000.00	IDR	2023-03-14	\N
1897	4	expense	marketing_spend	836000.00	IDR	2023-10-08	\N
1898	4	expense	software	53933000.00	IDR	2025-09-19	69
1899	4	expense	marketing_spend	39839000.00	IDR	2023-07-01	85
1900	4	expense	marketing_spend	60006000.00	IDR	2025-10-01	67
1901	4	expense	software	56857000.00	IDR	2024-06-22	87
1902	4	expense	marketing_spend	46795000.00	IDR	2025-12-22	80
1903	4	expense	software	70256000.00	IDR	2025-09-20	74
1904	4	expense	marketing_spend	31498000.00	IDR	2024-08-28	80
1905	4	revenue	client_payment	481645000.00	IDR	2024-08-11	\N
1906	4	expense	office_supplies	26167000.00	IDR	2023-12-27	68
1907	4	expense	consulting	52917000.00	IDR	2023-09-20	77
1908	4	expense	office_supplies	67242000.00	IDR	2025-04-23	\N
1909	4	expense	travel	23416000.00	IDR	2023-05-05	78
1910	4	expense	consulting	21076000.00	IDR	2025-06-24	77
1911	4	expense	consulting	73007000.00	IDR	2024-11-26	72
1912	4	expense	travel	24819000.00	IDR	2023-12-08	83
1913	4	expense	marketing_spend	9003000.00	IDR	2024-11-06	\N
1914	4	revenue	client_payment	475388000.00	IDR	2023-07-04	77
1915	4	expense	consulting	72996000.00	IDR	2023-05-10	82
1916	4	expense	training	16995000.00	IDR	2025-03-21	70
1917	4	expense	software	23357000.00	IDR	2024-11-09	76
1918	5	revenue	subscription_revenue	470307000.00	IDR	2025-12-14	88
1919	5	revenue	consulting_income	396715000.00	IDR	2024-09-09	97
1920	5	revenue	subscription_revenue	21720000.00	IDR	2025-03-31	100
1921	5	revenue	licensing	431682000.00	IDR	2025-04-30	104
1922	5	revenue	subscription_revenue	52301000.00	IDR	2024-02-02	100
1923	5	expense	consulting	62825000.00	IDR	2023-02-17	111
1924	5	expense	office_supplies	16373000.00	IDR	2025-08-23	108
1925	5	expense	office_supplies	7626000.00	IDR	2024-07-24	\N
1926	5	expense	marketing_spend	42750000.00	IDR	2025-10-14	88
1927	5	expense	consulting	61063000.00	IDR	2024-04-03	102
1928	5	expense	travel	31908000.00	IDR	2025-09-03	99
1929	5	expense	marketing_spend	24987000.00	IDR	2023-06-21	108
1930	5	revenue	subscription_revenue	107803000.00	IDR	2024-05-26	\N
1931	5	revenue	consulting_income	310162000.00	IDR	2024-04-21	111
1932	5	revenue	consulting_income	129752000.00	IDR	2023-11-05	98
1933	5	revenue	consulting_income	436357000.00	IDR	2025-09-27	94
1934	5	expense	consulting	76766000.00	IDR	2025-09-16	102
1935	5	expense	marketing_spend	79422000.00	IDR	2025-05-21	91
1936	5	expense	office_supplies	10357000.00	IDR	2023-09-06	104
1937	5	revenue	consulting_income	435526000.00	IDR	2025-10-11	101
1938	5	revenue	consulting_income	74233000.00	IDR	2025-05-06	\N
1939	5	expense	consulting	9583000.00	IDR	2024-07-09	\N
1940	5	expense	training	71186000.00	IDR	2023-10-17	93
1941	5	expense	marketing_spend	16516000.00	IDR	2025-01-30	110
1942	5	expense	consulting	37874000.00	IDR	2023-10-05	98
1943	5	revenue	consulting_income	9861000.00	IDR	2025-08-21	92
1944	5	revenue	client_payment	159361000.00	IDR	2023-07-12	110
1945	5	expense	consulting	7758000.00	IDR	2023-11-17	107
1946	5	revenue	subscription_revenue	175754000.00	IDR	2024-07-16	94
1947	5	expense	office_supplies	46841000.00	IDR	2025-04-05	107
1948	5	expense	training	43373000.00	IDR	2023-11-09	90
1949	5	revenue	subscription_revenue	143593000.00	IDR	2023-09-17	91
1950	5	expense	training	51657000.00	IDR	2024-07-21	106
1951	5	expense	marketing_spend	69733000.00	IDR	2024-03-04	103
1952	5	revenue	subscription_revenue	494598000.00	IDR	2023-10-28	107
1953	5	revenue	consulting_income	437934000.00	IDR	2023-10-08	89
1954	5	expense	office_supplies	34147000.00	IDR	2025-10-21	97
1955	5	expense	software	44900000.00	IDR	2025-08-29	100
1956	5	expense	training	25494000.00	IDR	2024-03-14	107
1957	5	expense	marketing_spend	66722000.00	IDR	2025-06-23	101
1958	5	expense	consulting	54892000.00	IDR	2024-12-14	101
1959	5	revenue	licensing	428409000.00	IDR	2025-05-18	99
1960	5	revenue	subscription_revenue	194316000.00	IDR	2023-01-22	111
1961	5	revenue	licensing	265371000.00	IDR	2024-11-03	97
1962	5	revenue	licensing	458325000.00	IDR	2024-07-13	88
1963	5	revenue	licensing	322629000.00	IDR	2024-06-02	110
1964	5	expense	travel	77697000.00	IDR	2025-08-22	110
1965	5	expense	marketing_spend	36468000.00	IDR	2023-08-01	111
1966	5	revenue	client_payment	308396000.00	IDR	2023-12-29	110
1967	5	expense	software	6809000.00	IDR	2023-04-25	91
1968	5	expense	marketing_spend	5174000.00	IDR	2024-07-22	105
1969	5	expense	software	52477000.00	IDR	2024-10-10	98
1970	5	expense	software	72477000.00	IDR	2025-11-23	99
1971	5	revenue	consulting_income	211107000.00	IDR	2023-05-14	89
1972	5	revenue	subscription_revenue	365834000.00	IDR	2023-04-02	102
1973	5	expense	software	55160000.00	IDR	2023-01-07	108
1974	5	expense	training	28185000.00	IDR	2023-06-26	106
1975	5	expense	office_supplies	7235000.00	IDR	2024-01-09	\N
1976	5	expense	software	25537000.00	IDR	2023-12-13	88
1977	5	expense	software	51108000.00	IDR	2024-05-20	111
1978	5	expense	marketing_spend	51457000.00	IDR	2024-01-27	\N
1979	5	expense	marketing_spend	10792000.00	IDR	2024-08-10	110
1980	5	revenue	subscription_revenue	284695000.00	IDR	2024-07-12	94
1981	5	expense	software	78346000.00	IDR	2024-06-25	102
1982	5	revenue	licensing	291455000.00	IDR	2025-12-07	108
1983	5	expense	marketing_spend	55026000.00	IDR	2025-02-28	106
1984	5	revenue	subscription_revenue	496909000.00	IDR	2024-08-14	108
1985	5	revenue	licensing	49925000.00	IDR	2024-03-22	96
1986	5	expense	travel	73769000.00	IDR	2024-01-17	108
1987	5	expense	office_supplies	47028000.00	IDR	2023-03-11	100
1988	5	expense	travel	50432000.00	IDR	2023-01-17	\N
1989	5	revenue	consulting_income	170683000.00	IDR	2024-01-19	91
1990	5	expense	consulting	13187000.00	IDR	2023-02-14	112
1991	5	expense	training	36624000.00	IDR	2025-03-28	101
1992	5	expense	software	20355000.00	IDR	2025-09-15	98
1993	5	expense	consulting	3402000.00	IDR	2024-04-24	\N
1994	5	expense	training	8807000.00	IDR	2025-03-31	96
1995	5	expense	software	41074000.00	IDR	2025-12-09	\N
1996	5	revenue	subscription_revenue	69296000.00	IDR	2023-07-05	89
1997	5	expense	software	64159000.00	IDR	2025-08-01	93
1998	5	revenue	subscription_revenue	104201000.00	IDR	2023-06-14	97
1999	5	revenue	subscription_revenue	221092000.00	IDR	2025-02-05	92
2000	5	revenue	subscription_revenue	175632000.00	IDR	2025-03-18	109
2001	5	expense	office_supplies	53541000.00	IDR	2024-05-12	110
2002	5	expense	travel	31128000.00	IDR	2025-03-29	92
2003	5	expense	consulting	65619000.00	IDR	2025-03-17	101
2004	5	expense	consulting	39167000.00	IDR	2023-02-25	106
2005	5	revenue	subscription_revenue	385083000.00	IDR	2025-10-23	98
2006	5	expense	training	48014000.00	IDR	2024-04-16	90
2007	5	revenue	subscription_revenue	26903000.00	IDR	2024-11-26	90
2008	5	expense	software	34172000.00	IDR	2025-09-11	100
2009	5	revenue	consulting_income	93861000.00	IDR	2023-08-06	104
2010	5	expense	travel	27834000.00	IDR	2025-04-08	108
2011	5	expense	travel	13039000.00	IDR	2025-02-25	104
2012	5	expense	travel	38994000.00	IDR	2025-04-02	\N
2013	5	expense	travel	24376000.00	IDR	2023-08-26	108
2014	5	expense	office_supplies	40265000.00	IDR	2024-11-17	110
2015	5	expense	consulting	9111000.00	IDR	2025-12-24	101
2016	5	expense	marketing_spend	6585000.00	IDR	2024-06-12	110
2017	5	revenue	consulting_income	220270000.00	IDR	2023-09-06	89
2018	5	expense	office_supplies	29495000.00	IDR	2025-01-26	\N
2019	5	expense	consulting	54065000.00	IDR	2024-07-01	88
2020	5	revenue	licensing	211445000.00	IDR	2023-03-14	97
2021	5	expense	consulting	58606000.00	IDR	2024-05-24	100
2022	5	revenue	client_payment	67397000.00	IDR	2025-06-01	103
2023	5	expense	consulting	77754000.00	IDR	2025-12-08	95
2024	5	expense	travel	6308000.00	IDR	2023-07-27	92
2025	5	expense	marketing_spend	6485000.00	IDR	2024-09-10	\N
2026	5	expense	travel	14878000.00	IDR	2023-06-12	111
2027	5	expense	office_supplies	77220000.00	IDR	2024-06-18	106
2028	5	expense	training	41220000.00	IDR	2024-05-14	\N
2029	5	expense	travel	30064000.00	IDR	2025-06-13	112
2030	5	expense	marketing_spend	62309000.00	IDR	2023-04-04	109
2031	5	expense	software	54321000.00	IDR	2024-02-29	101
2032	5	revenue	consulting_income	330320000.00	IDR	2024-10-13	102
2033	5	revenue	subscription_revenue	13946000.00	IDR	2024-08-12	90
2034	5	expense	training	66193000.00	IDR	2024-11-04	108
2035	5	expense	office_supplies	74404000.00	IDR	2024-10-16	98
2036	5	expense	office_supplies	12312000.00	IDR	2025-10-18	\N
2037	5	revenue	subscription_revenue	338128000.00	IDR	2023-06-10	89
2038	5	expense	training	78799000.00	IDR	2025-12-20	111
2039	5	expense	consulting	60118000.00	IDR	2023-03-02	102
2040	5	revenue	subscription_revenue	314011000.00	IDR	2023-02-17	101
2041	5	expense	consulting	44604000.00	IDR	2025-02-07	95
2042	5	expense	software	30399000.00	IDR	2023-09-10	\N
2043	5	revenue	subscription_revenue	109596000.00	IDR	2024-01-01	97
2044	5	expense	marketing_spend	78316000.00	IDR	2024-03-21	99
2045	5	expense	training	22455000.00	IDR	2023-08-05	108
2046	5	expense	marketing_spend	76827000.00	IDR	2025-10-25	98
2047	5	expense	office_supplies	18163000.00	IDR	2025-08-08	112
2048	5	expense	office_supplies	12726000.00	IDR	2025-03-30	\N
2049	5	expense	training	66423000.00	IDR	2023-12-19	108
2050	5	expense	travel	30792000.00	IDR	2025-04-20	101
2051	5	revenue	client_payment	311344000.00	IDR	2025-10-27	107
2052	5	expense	training	45733000.00	IDR	2024-10-27	88
2053	5	expense	software	45631000.00	IDR	2025-01-28	90
2054	5	revenue	consulting_income	278268000.00	IDR	2023-11-27	\N
2055	5	expense	marketing_spend	69997000.00	IDR	2024-02-14	110
2056	5	expense	consulting	5372000.00	IDR	2025-08-02	106
2057	5	expense	marketing_spend	48339000.00	IDR	2023-12-29	\N
2058	5	expense	training	51382000.00	IDR	2023-11-23	98
2059	5	revenue	client_payment	8407000.00	IDR	2025-04-12	109
2060	5	expense	office_supplies	69001000.00	IDR	2024-06-16	101
2061	5	expense	training	9854000.00	IDR	2025-12-29	108
2062	5	expense	office_supplies	38568000.00	IDR	2025-03-26	97
2063	5	expense	marketing_spend	61547000.00	IDR	2025-11-13	110
2064	5	expense	office_supplies	34401000.00	IDR	2024-06-21	92
2065	5	expense	training	60336000.00	IDR	2025-01-20	93
2066	5	expense	consulting	11528000.00	IDR	2024-03-06	103
2067	5	expense	consulting	51434000.00	IDR	2025-10-03	110
2068	5	expense	consulting	27527000.00	IDR	2025-07-11	98
2069	5	expense	training	22169000.00	IDR	2023-10-31	92
2070	5	expense	travel	17838000.00	IDR	2024-08-19	99
2071	5	expense	marketing_spend	12833000.00	IDR	2025-06-19	103
2072	5	expense	software	59550000.00	IDR	2024-08-21	92
2073	5	expense	consulting	51014000.00	IDR	2024-09-12	94
2074	5	revenue	client_payment	133413000.00	IDR	2025-11-24	111
2075	5	expense	training	72020000.00	IDR	2023-11-16	\N
2076	5	expense	training	25281000.00	IDR	2023-12-13	103
2077	5	expense	office_supplies	14196000.00	IDR	2023-01-30	\N
2078	5	expense	travel	27521000.00	IDR	2023-11-04	95
2079	5	expense	marketing_spend	63184000.00	IDR	2025-10-18	99
2080	5	expense	marketing_spend	72523000.00	IDR	2024-04-12	104
2081	5	expense	consulting	53207000.00	IDR	2024-11-05	91
2082	5	expense	consulting	44352000.00	IDR	2023-06-12	111
2083	5	expense	travel	35841000.00	IDR	2024-06-08	95
2084	5	expense	software	55238000.00	IDR	2024-04-12	95
2085	5	expense	office_supplies	14359000.00	IDR	2024-06-28	\N
2086	5	expense	travel	59500000.00	IDR	2023-09-29	90
2087	5	expense	travel	16777000.00	IDR	2025-09-04	112
2088	5	expense	training	70555000.00	IDR	2023-05-30	108
2089	5	revenue	client_payment	223740000.00	IDR	2024-03-16	91
2090	5	expense	consulting	45632000.00	IDR	2025-06-25	91
2091	5	expense	software	47197000.00	IDR	2025-07-23	112
2092	5	expense	consulting	60414000.00	IDR	2023-12-28	103
2093	5	expense	office_supplies	41233000.00	IDR	2024-09-05	\N
2094	5	expense	training	20072000.00	IDR	2025-10-27	105
2095	5	expense	office_supplies	9095000.00	IDR	2025-09-25	93
2096	5	revenue	consulting_income	250415000.00	IDR	2025-06-03	112
2097	5	expense	travel	74039000.00	IDR	2024-01-10	108
2098	5	revenue	client_payment	382612000.00	IDR	2024-09-17	104
2099	5	expense	training	37856000.00	IDR	2024-03-06	107
2100	5	expense	software	26036000.00	IDR	2023-12-18	100
2101	5	expense	training	53075000.00	IDR	2025-08-28	104
2102	5	expense	office_supplies	62424000.00	IDR	2025-08-24	96
2103	5	expense	consulting	29789000.00	IDR	2024-12-25	111
2104	5	expense	consulting	36087000.00	IDR	2025-05-04	100
2105	5	revenue	consulting_income	32377000.00	IDR	2023-10-14	108
2106	5	expense	consulting	1754000.00	IDR	2024-02-19	\N
2107	5	revenue	licensing	150924000.00	IDR	2025-05-25	98
2108	5	expense	consulting	44734000.00	IDR	2025-10-27	94
2109	5	expense	consulting	8725000.00	IDR	2025-09-09	98
2110	5	expense	training	37696000.00	IDR	2023-04-05	\N
2111	5	expense	office_supplies	55087000.00	IDR	2025-09-24	\N
2112	5	revenue	consulting_income	34362000.00	IDR	2024-07-19	98
2113	5	expense	office_supplies	73904000.00	IDR	2023-06-01	92
2114	5	expense	marketing_spend	33219000.00	IDR	2024-09-04	92
2115	5	expense	training	7223000.00	IDR	2024-06-17	106
2116	5	expense	consulting	55228000.00	IDR	2023-05-20	112
2117	5	expense	marketing_spend	56970000.00	IDR	2025-07-02	99
2118	5	expense	software	14894000.00	IDR	2025-01-11	102
2119	5	expense	marketing_spend	77721000.00	IDR	2023-02-17	107
2120	5	revenue	consulting_income	216529000.00	IDR	2025-12-18	89
2121	5	revenue	licensing	13020000.00	IDR	2025-10-29	89
2122	5	expense	consulting	63253000.00	IDR	2024-11-14	106
2123	5	expense	marketing_spend	6229000.00	IDR	2023-08-19	105
2124	5	expense	training	67735000.00	IDR	2024-01-26	102
2125	5	expense	marketing_spend	34590000.00	IDR	2023-11-08	102
2126	5	expense	travel	14698000.00	IDR	2025-12-16	102
2127	5	expense	marketing_spend	65653000.00	IDR	2025-04-02	88
2128	5	expense	travel	49970000.00	IDR	2024-04-06	88
2129	5	expense	software	20856000.00	IDR	2024-10-30	109
2130	5	expense	marketing_spend	53299000.00	IDR	2024-12-27	106
2131	5	expense	marketing_spend	69406000.00	IDR	2023-10-31	112
2132	5	revenue	subscription_revenue	54944000.00	IDR	2023-09-18	89
2133	5	expense	travel	26331000.00	IDR	2024-03-03	95
2134	5	revenue	subscription_revenue	215020000.00	IDR	2024-12-28	94
2135	5	revenue	consulting_income	65939000.00	IDR	2023-02-22	\N
2136	5	expense	marketing_spend	68364000.00	IDR	2025-07-04	89
2137	5	expense	software	16609000.00	IDR	2023-07-10	91
2138	5	expense	training	73080000.00	IDR	2023-11-30	91
2139	5	expense	travel	75268000.00	IDR	2024-10-10	99
2140	5	expense	software	78815000.00	IDR	2025-09-05	99
2141	5	expense	travel	75603000.00	IDR	2025-05-10	100
2142	5	expense	travel	28504000.00	IDR	2023-05-14	\N
2143	5	expense	marketing_spend	24195000.00	IDR	2023-06-22	\N
2144	5	expense	office_supplies	70100000.00	IDR	2024-10-24	96
2145	5	revenue	subscription_revenue	92792000.00	IDR	2023-11-15	104
2146	5	revenue	consulting_income	382332000.00	IDR	2024-08-23	94
2147	5	expense	office_supplies	65895000.00	IDR	2025-11-28	93
2148	5	expense	marketing_spend	64792000.00	IDR	2023-08-13	99
2149	5	expense	travel	39905000.00	IDR	2025-02-03	108
2150	5	expense	consulting	49829000.00	IDR	2024-11-10	88
2151	5	revenue	consulting_income	21940000.00	IDR	2025-04-14	\N
2152	5	revenue	consulting_income	382439000.00	IDR	2023-11-20	93
2153	5	revenue	licensing	449108000.00	IDR	2023-08-19	90
2154	5	expense	office_supplies	78673000.00	IDR	2025-06-20	\N
2155	5	revenue	client_payment	159158000.00	IDR	2023-09-20	96
2156	5	expense	training	29374000.00	IDR	2023-07-17	110
2157	5	expense	marketing_spend	66521000.00	IDR	2024-03-25	92
2158	5	expense	software	18199000.00	IDR	2025-04-07	91
2159	5	expense	training	8597000.00	IDR	2024-09-08	93
2160	5	expense	office_supplies	53535000.00	IDR	2024-06-30	106
2161	5	expense	software	26370000.00	IDR	2023-03-12	92
2162	5	expense	office_supplies	50624000.00	IDR	2023-01-30	93
2163	5	revenue	client_payment	418513000.00	IDR	2024-10-22	100
2164	5	revenue	consulting_income	244503000.00	IDR	2025-04-10	108
2165	5	expense	software	36365000.00	IDR	2023-08-30	102
2166	5	expense	marketing_spend	61527000.00	IDR	2024-11-21	\N
2167	5	expense	software	20572000.00	IDR	2025-07-23	103
2168	5	expense	marketing_spend	68526000.00	IDR	2023-05-10	96
2169	5	expense	office_supplies	51455000.00	IDR	2023-09-16	\N
2170	5	revenue	consulting_income	415889000.00	IDR	2024-08-28	110
2171	5	revenue	licensing	156980000.00	IDR	2025-10-30	90
3309	5	expense	travel	61810000.00	IDR	2026-04-22	\N
2172	5	revenue	subscription_revenue	75146000.00	IDR	2023-02-04	112
2173	5	revenue	licensing	265159000.00	IDR	2025-12-22	106
2174	5	expense	training	29140000.00	IDR	2023-12-08	104
2175	5	expense	travel	54496000.00	IDR	2024-04-08	107
2176	5	expense	marketing_spend	12334000.00	IDR	2025-05-18	\N
2177	5	expense	consulting	4103000.00	IDR	2025-03-31	\N
2178	5	expense	training	77766000.00	IDR	2025-08-16	\N
2179	5	expense	marketing_spend	75064000.00	IDR	2024-09-30	96
2180	5	revenue	client_payment	34315000.00	IDR	2025-09-11	92
2181	5	expense	software	31421000.00	IDR	2025-03-11	101
2182	5	expense	software	66779000.00	IDR	2023-10-15	96
2183	5	expense	travel	58133000.00	IDR	2023-11-07	109
2184	5	revenue	subscription_revenue	337758000.00	IDR	2023-08-29	88
2185	5	expense	training	8388000.00	IDR	2024-04-20	103
2186	5	expense	consulting	65815000.00	IDR	2025-07-19	107
2187	5	revenue	licensing	438242000.00	IDR	2023-03-25	\N
2188	5	expense	consulting	9204000.00	IDR	2023-12-11	106
2189	5	expense	marketing_spend	69267000.00	IDR	2024-04-05	97
2190	5	expense	travel	79809000.00	IDR	2025-01-12	107
2191	5	revenue	consulting_income	419171000.00	IDR	2025-05-13	\N
2192	5	revenue	client_payment	433258000.00	IDR	2024-07-18	111
2193	5	expense	marketing_spend	40724000.00	IDR	2024-12-31	96
2194	5	revenue	client_payment	357982000.00	IDR	2025-10-10	106
2195	5	revenue	consulting_income	334486000.00	IDR	2025-09-26	112
2196	5	expense	training	30191000.00	IDR	2025-02-22	109
2197	5	revenue	client_payment	297220000.00	IDR	2023-07-14	91
2198	5	revenue	subscription_revenue	183547000.00	IDR	2025-05-13	107
2199	5	expense	marketing_spend	59596000.00	IDR	2025-08-01	102
2200	5	expense	training	3175000.00	IDR	2025-03-27	\N
2201	5	expense	marketing_spend	59602000.00	IDR	2024-03-18	88
2202	5	expense	travel	50516000.00	IDR	2025-04-24	97
2203	5	expense	marketing_spend	36639000.00	IDR	2025-01-04	\N
2204	5	expense	consulting	28320000.00	IDR	2024-07-20	\N
2205	5	expense	travel	26096000.00	IDR	2024-06-22	108
2206	5	expense	software	16909000.00	IDR	2024-10-21	105
2207	5	expense	consulting	62521000.00	IDR	2023-07-02	103
2208	5	expense	training	43151000.00	IDR	2024-10-10	95
2209	5	expense	travel	73151000.00	IDR	2024-10-02	100
2210	5	expense	marketing_spend	15058000.00	IDR	2025-09-21	96
2211	5	expense	office_supplies	71683000.00	IDR	2024-10-23	93
2212	5	revenue	subscription_revenue	293014000.00	IDR	2024-08-29	\N
2213	5	expense	training	14397000.00	IDR	2024-02-11	90
2214	5	revenue	consulting_income	426843000.00	IDR	2025-12-27	98
2215	5	expense	software	73716000.00	IDR	2024-08-24	111
2216	5	expense	travel	26042000.00	IDR	2024-05-18	89
2217	5	expense	marketing_spend	79416000.00	IDR	2024-03-24	95
2218	5	revenue	subscription_revenue	222976000.00	IDR	2023-01-26	92
2219	5	expense	travel	68631000.00	IDR	2025-04-28	102
2220	5	expense	training	15541000.00	IDR	2025-03-29	104
2221	5	expense	office_supplies	59794000.00	IDR	2024-06-23	99
2222	5	expense	consulting	72024000.00	IDR	2024-10-17	\N
2223	5	expense	travel	76656000.00	IDR	2024-05-20	110
2224	5	expense	training	10475000.00	IDR	2025-11-05	\N
2225	5	expense	training	25216000.00	IDR	2024-04-11	107
2226	5	expense	marketing_spend	56231000.00	IDR	2024-04-03	\N
2227	5	expense	training	66962000.00	IDR	2025-10-15	102
2228	5	expense	travel	76262000.00	IDR	2025-07-07	105
2229	5	expense	travel	71688000.00	IDR	2023-10-30	110
2230	5	revenue	licensing	37379000.00	IDR	2024-05-31	106
2231	5	expense	marketing_spend	2401000.00	IDR	2025-10-02	\N
2232	5	expense	software	78899000.00	IDR	2024-09-26	102
2233	5	expense	marketing_spend	24512000.00	IDR	2025-04-13	104
2234	5	revenue	licensing	432053000.00	IDR	2023-04-19	\N
2235	5	expense	consulting	47078000.00	IDR	2023-05-11	90
2236	5	expense	marketing_spend	13064000.00	IDR	2024-01-03	107
2237	5	expense	travel	52023000.00	IDR	2024-11-10	91
2238	5	revenue	consulting_income	289131000.00	IDR	2025-03-04	\N
2239	5	expense	office_supplies	55774000.00	IDR	2024-01-10	98
2240	5	revenue	licensing	92818000.00	IDR	2025-10-20	96
2241	5	revenue	licensing	203707000.00	IDR	2023-06-17	108
2242	5	expense	travel	42005000.00	IDR	2023-05-05	107
2243	5	expense	travel	54680000.00	IDR	2025-12-19	88
2244	5	revenue	licensing	195453000.00	IDR	2025-02-06	106
2245	5	expense	software	15241000.00	IDR	2024-03-23	93
2246	5	expense	travel	69793000.00	IDR	2025-02-05	\N
2247	5	expense	office_supplies	56568000.00	IDR	2023-12-30	\N
2248	5	expense	office_supplies	2621000.00	IDR	2023-03-21	\N
2249	5	expense	travel	64615000.00	IDR	2023-08-09	97
2250	5	expense	software	47290000.00	IDR	2025-10-16	91
2251	5	revenue	subscription_revenue	498684000.00	IDR	2025-07-20	\N
2252	5	expense	training	66575000.00	IDR	2023-05-15	91
2253	5	expense	consulting	11482000.00	IDR	2025-10-02	\N
2254	5	revenue	consulting_income	25587000.00	IDR	2023-07-22	103
2255	5	expense	travel	53148000.00	IDR	2025-12-25	104
2256	5	expense	training	51527000.00	IDR	2025-07-06	92
2257	5	expense	consulting	75551000.00	IDR	2025-02-11	101
2258	5	revenue	client_payment	248164000.00	IDR	2025-03-07	103
2259	5	expense	consulting	61713000.00	IDR	2023-03-27	104
2260	5	revenue	client_payment	157024000.00	IDR	2023-12-22	106
2261	5	expense	marketing_spend	4027000.00	IDR	2023-02-27	\N
2262	5	revenue	licensing	195526000.00	IDR	2023-04-18	105
2263	5	expense	marketing_spend	69922000.00	IDR	2024-01-01	104
2264	5	expense	marketing_spend	55995000.00	IDR	2023-07-22	\N
2265	5	expense	software	71410000.00	IDR	2024-02-21	90
2266	5	expense	training	51306000.00	IDR	2024-02-26	100
2267	5	expense	travel	73960000.00	IDR	2024-11-08	95
2268	5	expense	office_supplies	66160000.00	IDR	2023-04-02	100
2269	5	revenue	subscription_revenue	312773000.00	IDR	2024-09-26	101
2270	5	revenue	licensing	207556000.00	IDR	2025-02-11	101
2271	5	expense	software	65375000.00	IDR	2023-01-22	107
2272	5	expense	office_supplies	3536000.00	IDR	2025-07-08	\N
2273	5	revenue	subscription_revenue	39910000.00	IDR	2025-09-27	93
2274	5	revenue	licensing	87847000.00	IDR	2025-03-26	109
2275	5	expense	consulting	22919000.00	IDR	2023-09-02	91
2276	5	expense	software	76027000.00	IDR	2024-02-16	103
2277	5	revenue	client_payment	237134000.00	IDR	2023-03-19	95
2278	5	expense	software	6872000.00	IDR	2024-05-10	90
2279	5	expense	consulting	35161000.00	IDR	2023-03-26	107
2280	5	expense	training	61390000.00	IDR	2024-10-13	94
2281	5	revenue	client_payment	474552000.00	IDR	2023-12-26	96
2282	5	expense	software	72145000.00	IDR	2023-11-10	100
2283	5	expense	training	5279000.00	IDR	2024-11-18	94
2284	5	expense	office_supplies	2220000.00	IDR	2025-06-21	\N
2285	5	revenue	subscription_revenue	302822000.00	IDR	2023-10-21	93
2286	5	expense	consulting	4726000.00	IDR	2023-05-14	\N
2287	5	expense	training	1593000.00	IDR	2023-12-14	\N
2288	5	expense	consulting	29756000.00	IDR	2024-04-23	91
2289	5	revenue	client_payment	283542000.00	IDR	2023-09-03	112
2290	5	expense	marketing_spend	3009000.00	IDR	2023-06-01	\N
2291	5	revenue	consulting_income	468919000.00	IDR	2025-03-03	97
2292	5	expense	marketing_spend	19166000.00	IDR	2024-12-07	96
2293	5	expense	marketing_spend	36508000.00	IDR	2023-11-10	\N
2294	5	expense	consulting	18062000.00	IDR	2023-12-24	111
2295	5	expense	office_supplies	79931000.00	IDR	2025-01-23	\N
2296	5	expense	office_supplies	64475000.00	IDR	2025-04-20	102
2297	5	expense	training	68164000.00	IDR	2023-09-14	\N
2298	5	expense	consulting	16806000.00	IDR	2025-08-01	101
2299	5	expense	office_supplies	76199000.00	IDR	2024-10-29	98
2300	5	expense	software	57920000.00	IDR	2024-01-27	94
2301	5	expense	marketing_spend	52814000.00	IDR	2025-04-16	102
2302	5	expense	consulting	17238000.00	IDR	2025-07-15	91
2303	5	expense	training	33087000.00	IDR	2023-11-17	98
2304	5	expense	training	34656000.00	IDR	2023-02-18	\N
2305	5	expense	office_supplies	45478000.00	IDR	2023-11-16	111
2306	5	expense	training	62592000.00	IDR	2024-10-10	101
2307	5	expense	marketing_spend	10618000.00	IDR	2024-10-09	\N
2308	5	expense	training	42541000.00	IDR	2023-07-18	89
2309	5	expense	travel	1913000.00	IDR	2023-04-19	\N
2310	5	expense	travel	25201000.00	IDR	2024-02-20	\N
2311	5	expense	software	24743000.00	IDR	2024-10-08	107
2312	5	expense	office_supplies	38112000.00	IDR	2024-09-13	97
2313	5	revenue	subscription_revenue	450904000.00	IDR	2023-08-31	101
2314	5	expense	training	32892000.00	IDR	2025-08-19	108
2315	5	expense	consulting	55259000.00	IDR	2023-08-21	\N
2316	5	expense	software	72753000.00	IDR	2023-10-05	89
2317	5	expense	office_supplies	30474000.00	IDR	2025-01-12	88
2318	5	expense	training	45838000.00	IDR	2025-10-04	88
2319	5	expense	training	27638000.00	IDR	2025-01-27	90
2320	5	revenue	subscription_revenue	313895000.00	IDR	2023-08-16	92
2321	5	expense	marketing_spend	15931000.00	IDR	2023-06-20	97
2322	5	expense	office_supplies	1473000.00	IDR	2025-05-05	\N
2323	5	expense	consulting	68130000.00	IDR	2025-12-01	96
2324	5	expense	travel	39271000.00	IDR	2023-04-17	\N
2325	5	expense	marketing_spend	24670000.00	IDR	2024-11-22	101
2326	5	revenue	consulting_income	331408000.00	IDR	2023-09-25	89
2327	5	expense	training	1052000.00	IDR	2023-02-09	\N
2328	5	expense	software	72382000.00	IDR	2024-07-07	89
2329	5	expense	consulting	29470000.00	IDR	2025-04-13	101
2330	5	expense	software	75444000.00	IDR	2024-01-31	105
2331	5	expense	consulting	6848000.00	IDR	2023-06-23	109
2332	5	expense	consulting	68946000.00	IDR	2023-02-17	\N
2333	5	expense	travel	19588000.00	IDR	2023-11-12	90
2334	5	expense	software	62354000.00	IDR	2023-01-20	\N
2335	5	expense	marketing_spend	64598000.00	IDR	2023-05-25	\N
2336	5	revenue	consulting_income	317346000.00	IDR	2023-08-05	109
2337	5	expense	travel	56391000.00	IDR	2023-06-16	111
2338	5	revenue	client_payment	6901000.00	IDR	2024-03-06	95
2339	5	revenue	client_payment	196516000.00	IDR	2025-09-01	94
2340	5	expense	marketing_spend	79037000.00	IDR	2025-08-18	93
2341	5	expense	marketing_spend	47427000.00	IDR	2025-06-25	\N
2342	5	revenue	client_payment	44381000.00	IDR	2024-06-23	\N
2343	5	revenue	subscription_revenue	351484000.00	IDR	2024-01-21	90
2344	5	revenue	licensing	379362000.00	IDR	2024-08-30	100
2345	5	expense	training	51319000.00	IDR	2024-12-07	96
2346	5	expense	training	757000.00	IDR	2024-05-30	\N
2347	5	expense	software	5359000.00	IDR	2023-05-04	99
2348	5	expense	office_supplies	6580000.00	IDR	2025-07-02	110
2349	5	revenue	client_payment	162607000.00	IDR	2023-05-15	99
2350	5	expense	marketing_spend	67210000.00	IDR	2025-09-10	111
2351	5	expense	consulting	61120000.00	IDR	2024-01-25	111
2352	5	revenue	subscription_revenue	26136000.00	IDR	2025-08-03	102
2353	5	expense	office_supplies	37197000.00	IDR	2025-07-15	\N
2354	5	revenue	consulting_income	212701000.00	IDR	2024-10-10	92
2355	5	expense	marketing_spend	12121000.00	IDR	2023-12-20	101
2356	5	revenue	subscription_revenue	112412000.00	IDR	2023-11-03	103
2357	5	expense	software	1930000.00	IDR	2025-03-14	\N
2358	5	revenue	licensing	117731000.00	IDR	2025-10-19	111
2359	5	expense	software	39090000.00	IDR	2023-08-06	99
2360	5	revenue	licensing	354482000.00	IDR	2024-04-26	92
2361	5	expense	office_supplies	64329000.00	IDR	2024-09-22	88
2362	5	expense	consulting	50511000.00	IDR	2023-09-07	101
2363	5	expense	training	22695000.00	IDR	2023-09-20	110
2364	5	expense	office_supplies	5237000.00	IDR	2024-05-19	101
2365	5	revenue	licensing	345699000.00	IDR	2024-10-02	\N
2366	5	expense	office_supplies	62987000.00	IDR	2024-11-09	106
2367	5	expense	software	77245000.00	IDR	2024-04-13	106
2368	5	expense	training	19114000.00	IDR	2025-08-20	103
2369	5	expense	consulting	40975000.00	IDR	2023-10-31	112
2370	5	expense	travel	42433000.00	IDR	2024-06-28	111
2371	5	revenue	consulting_income	389829000.00	IDR	2023-10-21	96
2372	5	expense	travel	38005000.00	IDR	2024-11-01	88
2373	5	expense	training	38708000.00	IDR	2024-10-17	96
2374	5	expense	consulting	48461000.00	IDR	2024-01-21	108
2375	5	expense	training	48485000.00	IDR	2024-02-04	89
2376	5	expense	training	22740000.00	IDR	2023-01-23	101
2377	5	expense	software	11696000.00	IDR	2025-05-13	108
2378	5	revenue	consulting_income	389019000.00	IDR	2025-07-03	\N
2379	5	expense	training	12727000.00	IDR	2023-08-09	98
2380	5	expense	office_supplies	22221000.00	IDR	2024-08-06	102
2381	5	revenue	subscription_revenue	164788000.00	IDR	2024-10-30	89
2382	5	expense	consulting	11512000.00	IDR	2023-02-22	100
2383	5	expense	marketing_spend	26046000.00	IDR	2023-03-12	107
2384	5	expense	consulting	45336000.00	IDR	2023-04-25	104
2385	5	expense	marketing_spend	10723000.00	IDR	2023-10-14	90
2386	5	revenue	subscription_revenue	470361000.00	IDR	2025-01-07	112
2387	5	expense	consulting	6676000.00	IDR	2025-10-05	90
2388	5	expense	travel	42069000.00	IDR	2023-11-14	100
2389	5	expense	travel	65186000.00	IDR	2024-06-18	91
2390	5	revenue	client_payment	324155000.00	IDR	2024-04-06	89
2391	5	expense	travel	17676000.00	IDR	2023-10-09	92
2392	5	expense	consulting	31125000.00	IDR	2023-02-09	100
2393	5	expense	consulting	39480000.00	IDR	2025-04-29	110
2394	5	expense	travel	16170000.00	IDR	2025-10-03	95
2395	5	revenue	client_payment	292884000.00	IDR	2025-03-24	93
2396	5	revenue	client_payment	458024000.00	IDR	2024-06-28	97
2397	5	expense	training	31196000.00	IDR	2024-06-08	112
2398	5	expense	consulting	71855000.00	IDR	2024-08-07	108
2399	5	expense	office_supplies	48349000.00	IDR	2025-04-10	104
2400	5	revenue	client_payment	25622000.00	IDR	2024-02-26	111
2401	5	revenue	licensing	417300000.00	IDR	2024-09-13	106
2402	5	expense	travel	51897000.00	IDR	2024-03-20	96
2403	5	expense	consulting	1186000.00	IDR	2024-01-06	\N
2404	5	expense	software	40067000.00	IDR	2024-11-01	111
2405	5	expense	office_supplies	48225000.00	IDR	2025-09-10	103
2406	5	expense	consulting	63641000.00	IDR	2023-06-09	95
2407	5	expense	travel	68244000.00	IDR	2024-07-15	88
2408	5	expense	consulting	35716000.00	IDR	2023-07-19	93
2409	5	revenue	subscription_revenue	324657000.00	IDR	2025-02-02	\N
2410	5	revenue	consulting_income	328545000.00	IDR	2023-09-03	89
2411	5	expense	consulting	36663000.00	IDR	2024-02-24	\N
2412	5	revenue	client_payment	440744000.00	IDR	2023-12-24	\N
2413	5	revenue	client_payment	363780000.00	IDR	2024-07-13	106
2414	5	expense	marketing_spend	45146000.00	IDR	2023-11-10	110
2415	5	revenue	consulting_income	340620000.00	IDR	2025-06-04	103
2416	5	expense	office_supplies	14167000.00	IDR	2023-05-10	89
2417	5	expense	consulting	56850000.00	IDR	2024-07-01	94
2418	5	revenue	licensing	481779000.00	IDR	2025-07-06	110
2419	5	expense	marketing_spend	3721000.00	IDR	2025-06-10	\N
2420	5	expense	marketing_spend	39185000.00	IDR	2023-04-07	111
2421	5	expense	travel	47924000.00	IDR	2023-12-02	103
2422	5	expense	consulting	58151000.00	IDR	2024-12-11	98
2424	1	expense	training	44613000.00	IDR	2026-05-21	26
2425	1	expense	office_supplies	60132000.00	IDR	2026-03-03	21
2426	1	revenue	client_payment	59815000.00	IDR	2026-04-26	10
2427	1	revenue	consulting_income	341298000.00	IDR	2026-03-06	21
2428	1	expense	consulting	64450000.00	IDR	2026-05-12	\N
2429	1	expense	marketing_spend	27363000.00	IDR	2026-03-16	26
2430	1	expense	software	70143000.00	IDR	2026-05-28	13
2431	1	expense	marketing_spend	29634000.00	IDR	2026-01-24	25
2432	1	expense	training	44445000.00	IDR	2026-04-19	\N
2433	1	expense	training	70060000.00	IDR	2026-05-15	12
2434	1	expense	office_supplies	45207000.00	IDR	2026-05-12	\N
2435	1	expense	travel	46126000.00	IDR	2026-07-29	15
2436	1	revenue	client_payment	360067000.00	IDR	2026-02-06	21
2437	1	expense	software	68000000.00	IDR	2026-06-29	19
2438	1	expense	office_supplies	57219000.00	IDR	2026-05-20	\N
2439	1	expense	office_supplies	53646000.00	IDR	2026-07-24	6
2440	1	expense	marketing_spend	38416000.00	IDR	2026-04-21	\N
2441	1	revenue	licensing	9592000.00	IDR	2026-06-02	12
2442	1	expense	training	74171000.00	IDR	2026-02-21	25
2443	1	expense	office_supplies	37439000.00	IDR	2026-05-08	11
2444	1	expense	training	53179000.00	IDR	2026-03-16	22
2445	1	expense	travel	35188000.00	IDR	2026-05-12	6
2446	1	expense	software	77388000.00	IDR	2026-05-03	10
2447	1	expense	marketing_spend	21464000.00	IDR	2026-01-25	16
2448	1	revenue	consulting_income	77448000.00	IDR	2026-01-24	\N
2449	1	revenue	client_payment	307016000.00	IDR	2026-01-31	22
2450	1	expense	training	76518000.00	IDR	2026-06-12	13
2451	1	expense	travel	25213000.00	IDR	2026-07-16	25
2452	1	expense	office_supplies	55243000.00	IDR	2026-05-20	\N
2453	1	revenue	subscription_revenue	479347000.00	IDR	2026-05-10	\N
2454	1	expense	office_supplies	53551000.00	IDR	2026-07-20	\N
2455	1	expense	training	24619000.00	IDR	2026-07-26	20
2456	1	revenue	subscription_revenue	191123000.00	IDR	2026-04-10	\N
2457	1	expense	travel	66737000.00	IDR	2026-07-17	21
2458	1	expense	travel	40929000.00	IDR	2026-03-19	7
2459	1	expense	travel	39906000.00	IDR	2026-06-08	4
2460	1	expense	software	47383000.00	IDR	2026-06-09	24
2461	1	expense	training	18819000.00	IDR	2026-05-21	22
2462	1	expense	software	51849000.00	IDR	2026-06-15	6
2463	1	expense	travel	36255000.00	IDR	2026-02-18	8
2464	1	expense	marketing_spend	70250000.00	IDR	2026-05-16	6
2465	1	revenue	subscription_revenue	84393000.00	IDR	2026-04-10	19
2466	1	expense	training	33244000.00	IDR	2026-03-20	23
2467	1	revenue	subscription_revenue	135405000.00	IDR	2026-07-19	9
2468	1	expense	consulting	37522000.00	IDR	2026-05-04	18
2469	1	expense	training	63769000.00	IDR	2026-07-28	24
2470	1	revenue	subscription_revenue	119511000.00	IDR	2026-04-27	\N
2471	1	expense	office_supplies	43696000.00	IDR	2026-06-21	13
2472	1	revenue	client_payment	179215000.00	IDR	2026-05-24	7
2473	1	expense	training	17480000.00	IDR	2026-03-13	13
2474	1	expense	training	58531000.00	IDR	2026-05-25	4
2475	1	expense	training	10783000.00	IDR	2026-01-25	10
2476	1	expense	software	8662000.00	IDR	2026-04-02	20
2477	1	expense	software	51746000.00	IDR	2026-03-22	21
2478	1	expense	travel	23425000.00	IDR	2026-03-08	24
2479	1	expense	travel	33049000.00	IDR	2026-07-18	\N
2480	1	expense	travel	4773000.00	IDR	2026-03-02	\N
2481	1	revenue	client_payment	51466000.00	IDR	2026-03-31	14
2482	1	expense	office_supplies	48659000.00	IDR	2026-06-07	3
2483	1	revenue	consulting_income	161452000.00	IDR	2026-04-29	11
2484	1	expense	marketing_spend	70297000.00	IDR	2026-05-09	16
2485	1	expense	consulting	31246000.00	IDR	2026-04-02	\N
2486	1	revenue	consulting_income	439817000.00	IDR	2026-03-26	15
2487	1	expense	travel	23896000.00	IDR	2026-05-30	25
2488	1	expense	training	76552000.00	IDR	2026-01-15	15
2489	1	expense	travel	13138000.00	IDR	2026-01-10	3
2490	1	revenue	licensing	300492000.00	IDR	2026-03-19	\N
2491	1	revenue	subscription_revenue	181206000.00	IDR	2026-03-03	6
2492	1	expense	marketing_spend	17721000.00	IDR	2026-05-19	20
2493	1	revenue	consulting_income	445127000.00	IDR	2026-02-28	8
2494	1	revenue	licensing	272869000.00	IDR	2026-03-22	9
2495	1	revenue	client_payment	420579000.00	IDR	2026-06-16	6
2496	1	expense	training	65625000.00	IDR	2026-05-14	8
2497	1	expense	consulting	4689000.00	IDR	2026-01-03	\N
2498	1	expense	software	37749000.00	IDR	2026-06-23	\N
2499	1	expense	software	74193000.00	IDR	2026-04-13	\N
2500	1	expense	consulting	76090000.00	IDR	2026-03-12	15
2501	1	expense	software	30103000.00	IDR	2026-04-28	3
2502	1	expense	office_supplies	71782000.00	IDR	2026-03-21	19
2503	1	revenue	consulting_income	81121000.00	IDR	2026-04-01	\N
2504	1	expense	training	56247000.00	IDR	2026-06-13	3
2505	1	revenue	licensing	189533000.00	IDR	2026-02-05	11
2506	1	expense	travel	79905000.00	IDR	2026-02-25	8
2507	1	expense	marketing_spend	46675000.00	IDR	2026-04-11	12
2508	1	expense	training	65001000.00	IDR	2026-05-11	26
2509	1	revenue	subscription_revenue	367625000.00	IDR	2026-03-08	22
2510	1	expense	marketing_spend	47499000.00	IDR	2026-02-11	16
2511	1	expense	consulting	43385000.00	IDR	2026-04-10	16
2512	1	revenue	client_payment	424418000.00	IDR	2026-04-19	17
2513	1	expense	training	13837000.00	IDR	2026-02-15	11
2514	1	expense	software	13282000.00	IDR	2026-05-12	\N
2515	1	expense	marketing_spend	51544000.00	IDR	2026-04-06	23
2516	1	revenue	licensing	112015000.00	IDR	2026-06-06	22
2517	1	revenue	client_payment	492591000.00	IDR	2026-07-06	25
2518	1	revenue	licensing	310393000.00	IDR	2026-03-31	3
2519	1	expense	office_supplies	9851000.00	IDR	2026-04-02	2
2520	1	expense	office_supplies	73432000.00	IDR	2026-01-18	20
2521	1	expense	travel	64712000.00	IDR	2026-03-09	18
2522	1	expense	software	13634000.00	IDR	2026-05-24	14
2523	1	expense	marketing_spend	52633000.00	IDR	2026-03-22	7
2524	1	revenue	consulting_income	113985000.00	IDR	2026-03-31	11
2525	1	expense	consulting	32894000.00	IDR	2026-04-08	15
2526	1	revenue	consulting_income	372800000.00	IDR	2026-02-02	3
2527	1	expense	consulting	66885000.00	IDR	2026-04-24	20
2528	1	expense	training	50225000.00	IDR	2026-02-06	3
2529	1	expense	travel	21579000.00	IDR	2026-06-12	6
2530	1	expense	travel	44069000.00	IDR	2026-04-15	21
2531	1	expense	marketing_spend	61419000.00	IDR	2026-06-23	11
2532	1	expense	marketing_spend	61197000.00	IDR	2026-04-19	8
2533	1	expense	consulting	4991000.00	IDR	2026-04-13	\N
2534	1	expense	travel	21511000.00	IDR	2026-02-03	4
2535	1	expense	marketing_spend	49015000.00	IDR	2026-07-25	4
2536	1	expense	office_supplies	27232000.00	IDR	2026-02-26	17
2537	1	expense	marketing_spend	68181000.00	IDR	2026-01-05	20
2538	1	expense	office_supplies	41292000.00	IDR	2026-04-05	24
2539	1	revenue	subscription_revenue	271786000.00	IDR	2026-01-25	26
2540	1	revenue	subscription_revenue	471829000.00	IDR	2026-06-22	17
2541	1	revenue	licensing	46720000.00	IDR	2026-05-14	19
2542	1	expense	training	10834000.00	IDR	2026-04-18	15
2543	1	revenue	subscription_revenue	494258000.00	IDR	2026-06-18	\N
2544	1	expense	consulting	27924000.00	IDR	2026-03-07	3
2545	1	expense	consulting	67149000.00	IDR	2026-05-06	14
2546	1	revenue	consulting_income	405431000.00	IDR	2026-07-13	25
2547	1	expense	consulting	22036000.00	IDR	2026-04-13	7
2548	1	expense	training	4524000.00	IDR	2026-04-16	\N
2549	1	expense	marketing_spend	57821000.00	IDR	2026-06-24	10
2550	1	expense	consulting	78486000.00	IDR	2026-05-11	6
2551	1	expense	training	26143000.00	IDR	2026-03-28	3
2552	1	expense	travel	79111000.00	IDR	2026-02-14	\N
2553	1	expense	training	41739000.00	IDR	2026-01-28	17
2554	1	expense	software	2504000.00	IDR	2026-03-03	\N
2555	1	revenue	subscription_revenue	259272000.00	IDR	2026-03-11	8
2556	1	expense	marketing_spend	39189000.00	IDR	2026-03-25	11
2557	1	expense	marketing_spend	31482000.00	IDR	2026-05-19	10
2558	1	revenue	subscription_revenue	365727000.00	IDR	2026-07-28	2
2559	1	expense	training	5074000.00	IDR	2026-01-09	17
2560	1	expense	consulting	75290000.00	IDR	2026-03-10	20
2561	1	expense	marketing_spend	28661000.00	IDR	2026-02-17	10
2562	1	expense	software	54458000.00	IDR	2026-06-09	25
2563	1	expense	training	76604000.00	IDR	2026-05-12	23
2564	1	expense	training	7541000.00	IDR	2026-04-15	13
2565	1	revenue	licensing	77095000.00	IDR	2026-05-01	4
2566	1	revenue	client_payment	179748000.00	IDR	2026-06-28	19
2567	1	expense	consulting	26436000.00	IDR	2026-05-09	23
2568	1	revenue	client_payment	214306000.00	IDR	2026-02-13	22
2569	1	revenue	consulting_income	110293000.00	IDR	2026-04-19	2
2570	1	expense	office_supplies	68522000.00	IDR	2026-03-21	10
2571	1	expense	office_supplies	74823000.00	IDR	2026-05-04	11
2572	1	revenue	subscription_revenue	370831000.00	IDR	2026-01-21	13
2573	1	expense	marketing_spend	49850000.00	IDR	2026-02-14	25
2574	1	revenue	consulting_income	98703000.00	IDR	2026-04-20	\N
2575	1	revenue	subscription_revenue	325855000.00	IDR	2026-07-22	\N
2576	1	expense	marketing_spend	29345000.00	IDR	2026-05-14	2
2577	1	expense	consulting	67269000.00	IDR	2026-02-05	20
2578	1	revenue	subscription_revenue	282025000.00	IDR	2026-04-27	\N
2579	1	expense	marketing_spend	47524000.00	IDR	2026-06-21	\N
2580	1	expense	consulting	77393000.00	IDR	2026-04-30	7
2581	1	expense	training	65713000.00	IDR	2026-07-28	\N
2582	1	expense	travel	6627000.00	IDR	2026-05-16	15
2583	1	expense	training	8882000.00	IDR	2026-07-24	13
2584	1	expense	office_supplies	49145000.00	IDR	2026-02-09	11
2585	1	expense	software	2321000.00	IDR	2026-04-11	\N
2586	1	revenue	licensing	14027000.00	IDR	2026-01-19	21
2587	1	expense	training	9750000.00	IDR	2026-03-27	\N
2588	1	expense	consulting	76665000.00	IDR	2026-07-03	13
2589	1	expense	marketing_spend	19554000.00	IDR	2026-03-22	4
2590	1	expense	office_supplies	20088000.00	IDR	2026-02-18	18
2591	1	expense	training	38210000.00	IDR	2026-05-16	18
2592	1	revenue	subscription_revenue	195437000.00	IDR	2026-04-30	8
2593	1	expense	consulting	19435000.00	IDR	2026-03-10	2
2594	1	expense	marketing_spend	46511000.00	IDR	2026-05-14	15
2595	1	revenue	client_payment	283561000.00	IDR	2026-05-31	3
2596	1	revenue	subscription_revenue	231357000.00	IDR	2026-07-25	2
2597	1	revenue	consulting_income	203454000.00	IDR	2026-02-20	8
2598	1	revenue	subscription_revenue	264737000.00	IDR	2026-01-22	\N
2599	1	expense	travel	17640000.00	IDR	2026-07-25	18
2600	1	expense	travel	71971000.00	IDR	2026-01-10	9
2601	1	expense	marketing_spend	37465000.00	IDR	2026-06-11	\N
2602	1	expense	software	52105000.00	IDR	2026-01-13	\N
2603	1	expense	software	52219000.00	IDR	2026-01-02	10
2604	1	expense	marketing_spend	3680000.00	IDR	2026-03-08	\N
2605	1	revenue	subscription_revenue	275990000.00	IDR	2026-05-19	11
2606	1	revenue	client_payment	273127000.00	IDR	2026-04-11	14
2607	1	expense	software	2709000.00	IDR	2026-04-16	\N
2608	1	expense	travel	35402000.00	IDR	2026-02-13	19
2609	1	revenue	subscription_revenue	254900000.00	IDR	2026-03-13	7
2610	1	expense	marketing_spend	13679000.00	IDR	2026-03-30	10
2611	1	revenue	subscription_revenue	490580000.00	IDR	2026-05-13	24
2612	1	expense	office_supplies	69672000.00	IDR	2026-07-24	14
2613	1	expense	office_supplies	44099000.00	IDR	2026-07-28	9
2614	1	expense	marketing_spend	39942000.00	IDR	2026-05-26	15
2615	1	expense	consulting	6841000.00	IDR	2026-01-06	7
2616	1	expense	software	9423000.00	IDR	2026-03-19	\N
2617	1	expense	training	54476000.00	IDR	2026-03-20	7
2618	2	revenue	client_payment	174563000.00	IDR	2026-07-02	45
2619	2	expense	travel	19564000.00	IDR	2026-02-10	41
2620	2	expense	training	74633000.00	IDR	2026-01-18	32
2621	2	revenue	licensing	78079000.00	IDR	2026-01-06	\N
2622	2	expense	consulting	75882000.00	IDR	2026-06-10	44
2623	2	revenue	client_payment	52635000.00	IDR	2026-04-24	43
2624	2	expense	office_supplies	76271000.00	IDR	2026-04-24	31
2625	2	expense	consulting	20223000.00	IDR	2026-04-16	38
2626	2	expense	consulting	65482000.00	IDR	2026-05-21	42
2627	2	revenue	subscription_revenue	494518000.00	IDR	2026-07-14	43
2628	2	expense	software	69437000.00	IDR	2026-02-12	28
2629	2	expense	software	30936000.00	IDR	2026-06-15	36
2630	2	expense	software	49390000.00	IDR	2026-05-19	46
2631	2	expense	office_supplies	55550000.00	IDR	2026-04-26	38
2632	2	revenue	licensing	23537000.00	IDR	2026-02-20	28
2633	2	expense	office_supplies	53677000.00	IDR	2026-04-07	38
2634	2	expense	marketing_spend	4922000.00	IDR	2026-03-20	\N
2635	2	expense	training	41204000.00	IDR	2026-04-16	44
2636	2	revenue	licensing	401525000.00	IDR	2026-06-07	42
2637	2	expense	consulting	60149000.00	IDR	2026-01-04	28
2638	2	expense	office_supplies	31115000.00	IDR	2026-04-04	\N
2639	2	expense	software	44825000.00	IDR	2026-07-10	35
2640	2	expense	travel	8738000.00	IDR	2026-05-06	28
2641	2	expense	office_supplies	79801000.00	IDR	2026-05-12	36
2642	2	revenue	client_payment	274947000.00	IDR	2026-01-30	\N
2643	2	revenue	client_payment	231396000.00	IDR	2026-05-13	37
2644	2	expense	marketing_spend	8058000.00	IDR	2026-03-21	44
2645	2	expense	travel	71263000.00	IDR	2026-06-18	29
2646	2	revenue	consulting_income	54274000.00	IDR	2026-07-29	38
2647	2	revenue	consulting_income	173737000.00	IDR	2026-01-23	36
2648	2	expense	software	35580000.00	IDR	2026-01-26	\N
2649	2	expense	training	63694000.00	IDR	2026-02-03	28
2650	2	revenue	consulting_income	214407000.00	IDR	2026-04-24	\N
2651	2	expense	office_supplies	38151000.00	IDR	2026-01-13	45
2652	2	expense	office_supplies	51296000.00	IDR	2026-05-20	37
2653	2	expense	office_supplies	8896000.00	IDR	2026-01-03	\N
2654	2	expense	training	48589000.00	IDR	2026-07-18	31
2655	2	expense	travel	55650000.00	IDR	2026-07-12	30
2656	2	revenue	client_payment	291044000.00	IDR	2026-03-23	31
2657	2	expense	training	69367000.00	IDR	2026-07-09	38
2658	2	expense	training	14666000.00	IDR	2026-01-09	32
2659	2	expense	consulting	42282000.00	IDR	2026-07-09	40
2660	2	expense	consulting	16793000.00	IDR	2026-07-06	\N
2661	2	expense	software	28754000.00	IDR	2026-03-09	34
2662	2	expense	training	19894000.00	IDR	2026-06-03	\N
2663	2	expense	marketing_spend	25594000.00	IDR	2026-06-13	\N
2664	2	revenue	licensing	205973000.00	IDR	2026-04-29	34
2665	2	expense	marketing_spend	8699000.00	IDR	2026-07-30	46
2666	2	expense	marketing_spend	36341000.00	IDR	2026-04-07	36
2667	2	expense	consulting	31030000.00	IDR	2026-03-06	29
2668	2	expense	travel	28941000.00	IDR	2026-06-04	31
2669	2	revenue	licensing	272486000.00	IDR	2026-01-14	42
2670	2	revenue	licensing	218719000.00	IDR	2026-07-01	43
2671	2	expense	software	17619000.00	IDR	2026-02-15	46
2672	2	revenue	licensing	467896000.00	IDR	2026-05-19	\N
2673	2	expense	marketing_spend	49080000.00	IDR	2026-06-08	30
2674	2	revenue	subscription_revenue	58506000.00	IDR	2026-01-30	35
2675	2	expense	travel	72645000.00	IDR	2026-01-19	43
2676	2	expense	marketing_spend	57711000.00	IDR	2026-04-23	31
2677	2	expense	training	58914000.00	IDR	2026-03-15	29
2678	2	expense	consulting	44628000.00	IDR	2026-04-23	32
2679	2	revenue	client_payment	210253000.00	IDR	2026-06-13	38
2680	2	expense	training	13366000.00	IDR	2026-01-13	45
2681	2	revenue	consulting_income	411558000.00	IDR	2026-06-12	32
2682	2	revenue	client_payment	147278000.00	IDR	2026-07-23	37
2683	2	revenue	subscription_revenue	138521000.00	IDR	2026-05-15	42
2684	2	expense	software	25845000.00	IDR	2026-06-26	35
2685	2	expense	travel	15627000.00	IDR	2026-04-03	41
2686	2	expense	travel	68625000.00	IDR	2026-05-28	44
2687	2	expense	consulting	44286000.00	IDR	2026-03-07	37
2688	2	revenue	client_payment	412945000.00	IDR	2026-02-27	42
2689	2	expense	consulting	62966000.00	IDR	2026-02-13	\N
2690	2	revenue	licensing	343146000.00	IDR	2026-05-31	38
2691	2	expense	consulting	15447000.00	IDR	2026-04-03	46
2692	2	expense	marketing_spend	47700000.00	IDR	2026-03-15	45
2693	2	expense	training	4127000.00	IDR	2026-05-23	\N
2694	2	expense	software	57560000.00	IDR	2026-01-09	44
2695	2	expense	software	21606000.00	IDR	2026-07-22	37
2696	2	expense	marketing_spend	8447000.00	IDR	2026-03-08	30
2697	2	expense	office_supplies	5933000.00	IDR	2026-03-18	39
2698	2	revenue	client_payment	463353000.00	IDR	2026-04-22	42
2699	2	revenue	subscription_revenue	328812000.00	IDR	2026-01-03	\N
2700	2	revenue	licensing	105020000.00	IDR	2026-03-23	45
2701	2	revenue	consulting_income	489455000.00	IDR	2026-06-24	35
2702	2	expense	marketing_spend	49321000.00	IDR	2026-06-23	32
2703	2	expense	office_supplies	74932000.00	IDR	2026-04-20	46
2704	2	revenue	licensing	437538000.00	IDR	2026-03-07	42
2705	2	expense	training	27683000.00	IDR	2026-07-15	36
2706	2	revenue	client_payment	219526000.00	IDR	2026-01-14	\N
2707	2	expense	travel	37898000.00	IDR	2026-05-02	\N
2708	2	expense	marketing_spend	73248000.00	IDR	2026-02-01	\N
2709	2	expense	software	33929000.00	IDR	2026-03-13	46
2710	2	expense	office_supplies	76416000.00	IDR	2026-01-10	36
2711	2	expense	training	38075000.00	IDR	2026-07-25	30
2712	2	expense	software	65200000.00	IDR	2026-03-19	34
2713	2	revenue	consulting_income	146644000.00	IDR	2026-05-23	43
2714	2	expense	travel	31844000.00	IDR	2026-02-25	46
2715	2	expense	marketing_spend	47823000.00	IDR	2026-05-06	45
2716	2	expense	consulting	78279000.00	IDR	2026-07-26	43
2717	2	expense	consulting	44083000.00	IDR	2026-07-09	\N
2718	2	expense	travel	36906000.00	IDR	2026-07-18	42
2719	2	revenue	licensing	313013000.00	IDR	2026-04-27	45
2720	2	revenue	licensing	427960000.00	IDR	2026-07-30	34
2721	2	expense	travel	50538000.00	IDR	2026-07-19	42
2722	2	expense	marketing_spend	64794000.00	IDR	2026-05-15	39
2723	2	expense	marketing_spend	25291000.00	IDR	2026-06-28	37
2724	2	expense	travel	56515000.00	IDR	2026-02-03	39
2725	2	revenue	licensing	405902000.00	IDR	2026-02-27	\N
2726	2	expense	marketing_spend	21762000.00	IDR	2026-02-13	42
2727	2	expense	consulting	62142000.00	IDR	2026-05-13	29
2728	2	expense	marketing_spend	6134000.00	IDR	2026-03-10	36
2729	2	expense	office_supplies	830000.00	IDR	2026-04-11	\N
2730	2	expense	training	29746000.00	IDR	2026-06-26	34
2731	2	revenue	client_payment	39408000.00	IDR	2026-07-03	\N
2732	2	revenue	licensing	319186000.00	IDR	2026-05-06	41
2733	2	revenue	client_payment	298711000.00	IDR	2026-07-16	36
2734	2	revenue	subscription_revenue	248912000.00	IDR	2026-01-10	\N
2735	2	expense	travel	16114000.00	IDR	2026-05-09	38
2736	2	expense	marketing_spend	42420000.00	IDR	2026-04-18	35
2737	2	expense	office_supplies	68313000.00	IDR	2026-03-20	\N
2738	2	expense	consulting	6873000.00	IDR	2026-01-08	35
2739	2	revenue	subscription_revenue	474047000.00	IDR	2026-03-20	46
2740	2	revenue	subscription_revenue	6706000.00	IDR	2026-02-12	32
2741	2	expense	office_supplies	77136000.00	IDR	2026-05-07	\N
2742	2	revenue	licensing	93251000.00	IDR	2026-01-12	45
2743	2	revenue	subscription_revenue	212244000.00	IDR	2026-06-30	35
2744	2	revenue	subscription_revenue	389170000.00	IDR	2026-04-26	\N
2745	2	expense	consulting	62982000.00	IDR	2026-02-14	46
2746	2	expense	training	13730000.00	IDR	2026-05-11	28
2747	2	revenue	subscription_revenue	102339000.00	IDR	2026-02-02	34
2748	2	expense	marketing_spend	68898000.00	IDR	2026-02-01	34
2749	2	expense	travel	11000000.00	IDR	2026-06-02	38
2750	2	expense	consulting	78813000.00	IDR	2026-06-20	\N
2751	2	expense	consulting	25259000.00	IDR	2026-03-22	44
2752	2	revenue	consulting_income	484200000.00	IDR	2026-03-26	36
2753	2	revenue	consulting_income	210378000.00	IDR	2026-02-07	46
2754	2	expense	consulting	46626000.00	IDR	2026-05-21	39
2755	2	expense	software	21445000.00	IDR	2026-06-25	46
2756	2	expense	marketing_spend	13051000.00	IDR	2026-07-28	30
2757	2	expense	office_supplies	31766000.00	IDR	2026-07-27	35
2758	2	revenue	client_payment	496650000.00	IDR	2026-07-22	\N
2759	2	expense	travel	42293000.00	IDR	2026-02-04	\N
2760	2	expense	consulting	12516000.00	IDR	2026-07-11	31
2761	2	expense	office_supplies	13218000.00	IDR	2026-04-30	42
2762	2	expense	travel	62780000.00	IDR	2026-06-02	35
2763	2	expense	consulting	3725000.00	IDR	2026-01-16	\N
2764	2	expense	marketing_spend	9783000.00	IDR	2026-05-31	\N
2765	2	expense	office_supplies	1076000.00	IDR	2026-02-01	\N
2766	2	expense	office_supplies	72820000.00	IDR	2026-01-27	45
2767	2	revenue	subscription_revenue	174745000.00	IDR	2026-06-01	32
2768	2	expense	marketing_spend	35079000.00	IDR	2026-06-15	\N
2769	2	expense	software	73244000.00	IDR	2026-01-09	32
2770	2	expense	software	7821000.00	IDR	2026-04-14	\N
2771	2	expense	software	7686000.00	IDR	2026-03-30	34
2772	2	expense	office_supplies	3540000.00	IDR	2026-02-12	\N
2773	2	revenue	consulting_income	497939000.00	IDR	2026-04-11	39
2774	2	expense	consulting	16527000.00	IDR	2026-05-06	29
2775	2	expense	office_supplies	69711000.00	IDR	2026-01-09	\N
2776	2	revenue	licensing	63993000.00	IDR	2026-07-25	39
2777	2	revenue	subscription_revenue	439461000.00	IDR	2026-01-19	34
2778	2	expense	office_supplies	5994000.00	IDR	2026-02-13	32
2779	2	expense	consulting	18269000.00	IDR	2026-01-19	41
2780	2	expense	training	29500000.00	IDR	2026-05-23	41
2781	2	expense	training	1471000.00	IDR	2026-01-27	\N
2782	2	expense	software	8843000.00	IDR	2026-02-19	41
2783	2	expense	travel	11746000.00	IDR	2026-02-10	30
2784	2	revenue	subscription_revenue	5920000.00	IDR	2026-01-31	\N
2785	2	revenue	subscription_revenue	302578000.00	IDR	2026-01-30	31
2786	2	expense	software	23253000.00	IDR	2026-05-16	36
2787	2	revenue	subscription_revenue	495583000.00	IDR	2026-06-12	34
2788	2	revenue	subscription_revenue	190599000.00	IDR	2026-01-30	39
2789	2	expense	software	14945000.00	IDR	2026-06-29	\N
2790	2	expense	training	70895000.00	IDR	2026-02-22	40
2791	2	expense	training	37230000.00	IDR	2026-03-16	32
2792	2	expense	consulting	24533000.00	IDR	2026-04-10	39
2793	2	expense	consulting	23093000.00	IDR	2026-02-05	46
2794	2	expense	office_supplies	21662000.00	IDR	2026-06-12	\N
2795	2	expense	training	64731000.00	IDR	2026-05-06	32
2796	2	expense	marketing_spend	50687000.00	IDR	2026-01-11	30
2797	2	expense	marketing_spend	37469000.00	IDR	2026-02-28	35
2798	2	expense	travel	53006000.00	IDR	2026-03-14	32
2799	2	expense	consulting	75889000.00	IDR	2026-04-16	38
2800	2	revenue	consulting_income	136151000.00	IDR	2026-02-22	34
2801	2	expense	marketing_spend	48208000.00	IDR	2026-05-04	30
2802	2	expense	travel	49983000.00	IDR	2026-04-13	\N
2803	2	expense	consulting	32082000.00	IDR	2026-07-26	46
2804	2	expense	software	36874000.00	IDR	2026-04-17	28
2805	2	expense	software	66149000.00	IDR	2026-06-23	46
2806	2	expense	office_supplies	27255000.00	IDR	2026-04-08	31
2807	2	expense	office_supplies	58193000.00	IDR	2026-05-08	32
2808	2	expense	software	3749000.00	IDR	2026-03-05	\N
2809	2	expense	software	64515000.00	IDR	2026-06-10	39
2810	2	expense	office_supplies	32904000.00	IDR	2026-07-05	40
2811	2	expense	marketing_spend	49399000.00	IDR	2026-01-02	38
2812	2	revenue	consulting_income	206765000.00	IDR	2026-02-15	35
2813	2	expense	software	13537000.00	IDR	2026-05-07	44
2814	2	revenue	client_payment	316089000.00	IDR	2026-06-07	32
2815	2	revenue	licensing	159681000.00	IDR	2026-05-13	\N
2816	2	revenue	consulting_income	368473000.00	IDR	2026-03-12	42
2817	2	expense	software	5203000.00	IDR	2026-04-23	42
2818	2	expense	office_supplies	21858000.00	IDR	2026-02-23	40
2819	2	revenue	consulting_income	451924000.00	IDR	2026-02-10	44
2820	2	revenue	client_payment	350894000.00	IDR	2026-02-25	39
2821	2	expense	consulting	24097000.00	IDR	2026-06-04	29
2822	2	expense	office_supplies	35249000.00	IDR	2026-02-14	44
2823	2	revenue	client_payment	399829000.00	IDR	2026-01-19	28
2824	2	revenue	consulting_income	354225000.00	IDR	2026-06-01	34
2825	2	revenue	subscription_revenue	235423000.00	IDR	2026-05-15	46
2826	2	revenue	client_payment	90085000.00	IDR	2026-07-10	36
2827	2	expense	travel	29839000.00	IDR	2026-06-21	29
2828	2	revenue	licensing	78969000.00	IDR	2026-05-06	45
2829	2	expense	consulting	30945000.00	IDR	2026-05-26	43
2830	2	expense	office_supplies	7982000.00	IDR	2026-02-25	37
2831	2	expense	software	34505000.00	IDR	2026-07-01	28
2832	2	expense	marketing_spend	20845000.00	IDR	2026-01-19	45
2833	2	revenue	licensing	307892000.00	IDR	2026-04-16	28
2834	2	revenue	consulting_income	479658000.00	IDR	2026-05-17	45
2835	2	expense	marketing_spend	61041000.00	IDR	2026-04-28	41
2836	2	expense	marketing_spend	41813000.00	IDR	2026-03-14	45
2837	2	expense	travel	9097000.00	IDR	2026-01-17	36
2838	2	expense	consulting	34392000.00	IDR	2026-06-24	38
2839	2	revenue	subscription_revenue	448612000.00	IDR	2026-01-19	32
2840	2	expense	marketing_spend	62311000.00	IDR	2026-04-18	\N
2841	2	revenue	client_payment	39838000.00	IDR	2026-07-01	46
2842	2	expense	consulting	57034000.00	IDR	2026-03-09	\N
2843	2	expense	travel	29452000.00	IDR	2026-05-05	\N
2844	2	expense	marketing_spend	19937000.00	IDR	2026-02-04	32
2845	2	expense	travel	53552000.00	IDR	2026-05-27	40
2846	2	expense	travel	68319000.00	IDR	2026-02-12	42
2847	2	expense	travel	44097000.00	IDR	2026-07-31	37
2848	2	expense	travel	22819000.00	IDR	2026-03-05	31
2849	2	expense	consulting	14478000.00	IDR	2026-02-28	46
2850	2	revenue	consulting_income	324648000.00	IDR	2026-05-25	38
2851	2	expense	travel	33522000.00	IDR	2026-03-15	39
2852	2	revenue	consulting_income	155224000.00	IDR	2026-05-11	\N
2853	2	revenue	licensing	492261000.00	IDR	2026-07-07	42
2854	2	expense	consulting	41850000.00	IDR	2026-04-22	30
2855	2	expense	software	60459000.00	IDR	2026-03-11	44
2856	2	expense	office_supplies	6254000.00	IDR	2026-04-18	46
2857	2	expense	consulting	2512000.00	IDR	2026-03-30	\N
2858	2	expense	software	29824000.00	IDR	2026-01-06	42
2859	2	expense	marketing_spend	23073000.00	IDR	2026-04-09	35
2860	2	expense	training	52702000.00	IDR	2026-06-18	44
2861	2	revenue	client_payment	235783000.00	IDR	2026-01-21	\N
2862	2	expense	software	55528000.00	IDR	2026-04-28	40
2863	2	expense	office_supplies	15720000.00	IDR	2026-05-23	\N
2864	2	expense	office_supplies	52311000.00	IDR	2026-01-03	44
2865	2	expense	marketing_spend	21877000.00	IDR	2026-07-31	35
2866	3	expense	software	52171000.00	IDR	2026-01-12	53
2867	3	expense	office_supplies	49242000.00	IDR	2026-02-28	53
2868	3	revenue	licensing	98265000.00	IDR	2026-07-30	64
2869	3	expense	consulting	58465000.00	IDR	2026-01-29	\N
2870	3	expense	marketing_spend	35828000.00	IDR	2026-04-08	55
2871	3	expense	travel	73529000.00	IDR	2026-06-26	63
2872	3	expense	office_supplies	32086000.00	IDR	2026-02-07	64
2873	3	expense	travel	15002000.00	IDR	2026-05-21	59
2874	3	expense	marketing_spend	78744000.00	IDR	2026-01-06	60
2875	3	expense	marketing_spend	29503000.00	IDR	2026-07-15	62
2876	3	expense	marketing_spend	35631000.00	IDR	2026-05-05	60
2877	3	expense	training	39593000.00	IDR	2026-05-28	53
2878	3	expense	office_supplies	61907000.00	IDR	2026-06-02	56
2879	3	expense	marketing_spend	27730000.00	IDR	2026-04-16	62
2880	3	expense	marketing_spend	29893000.00	IDR	2026-03-16	\N
2881	3	expense	software	72969000.00	IDR	2026-06-20	57
2882	3	expense	marketing_spend	59176000.00	IDR	2026-05-06	50
2883	3	revenue	consulting_income	253603000.00	IDR	2026-04-11	53
2884	3	expense	consulting	62225000.00	IDR	2026-04-27	\N
2885	3	revenue	consulting_income	133890000.00	IDR	2026-02-21	\N
2886	3	expense	consulting	3558000.00	IDR	2026-02-21	\N
2887	3	revenue	client_payment	285561000.00	IDR	2026-02-05	58
2888	3	expense	software	61402000.00	IDR	2026-01-09	62
2889	3	expense	travel	38124000.00	IDR	2026-05-10	56
2890	3	expense	consulting	55574000.00	IDR	2026-05-31	54
2891	3	revenue	client_payment	488267000.00	IDR	2026-05-30	\N
2892	3	expense	software	73578000.00	IDR	2026-07-08	58
2893	3	expense	software	11418000.00	IDR	2026-05-04	49
2894	3	expense	consulting	25285000.00	IDR	2026-07-07	61
2895	3	expense	consulting	68805000.00	IDR	2026-05-28	57
2896	3	revenue	consulting_income	98597000.00	IDR	2026-07-17	59
2897	3	expense	marketing_spend	78992000.00	IDR	2026-03-20	64
2898	3	expense	software	11230000.00	IDR	2026-07-13	50
2899	3	expense	software	78856000.00	IDR	2026-05-21	\N
2900	3	expense	office_supplies	38400000.00	IDR	2026-07-06	62
2901	3	expense	consulting	69988000.00	IDR	2026-03-17	58
2902	3	revenue	client_payment	287824000.00	IDR	2026-02-14	52
2903	3	expense	consulting	77427000.00	IDR	2026-02-22	\N
2904	3	expense	consulting	66405000.00	IDR	2026-05-28	49
2905	3	revenue	subscription_revenue	459904000.00	IDR	2026-03-16	61
2906	3	expense	consulting	63834000.00	IDR	2026-07-12	57
2907	3	expense	travel	62561000.00	IDR	2026-05-18	54
2908	3	expense	software	68054000.00	IDR	2026-02-04	61
2909	3	expense	software	2098000.00	IDR	2026-07-04	\N
2910	3	expense	marketing_spend	11590000.00	IDR	2026-01-18	49
2911	3	revenue	consulting_income	94059000.00	IDR	2026-06-09	\N
2912	3	expense	consulting	43385000.00	IDR	2026-07-11	61
2913	3	expense	travel	14340000.00	IDR	2026-01-13	50
2914	3	expense	consulting	11867000.00	IDR	2026-04-12	63
2915	3	expense	training	24523000.00	IDR	2026-03-30	51
2916	3	revenue	subscription_revenue	30246000.00	IDR	2026-06-10	\N
2917	3	revenue	client_payment	159500000.00	IDR	2026-04-04	64
2918	3	expense	office_supplies	61322000.00	IDR	2026-02-22	50
2919	3	expense	training	42995000.00	IDR	2026-01-13	\N
2920	3	expense	software	12108000.00	IDR	2026-03-07	49
2921	3	expense	travel	41651000.00	IDR	2026-02-26	49
2922	3	revenue	licensing	108422000.00	IDR	2026-03-29	54
2923	3	expense	training	57482000.00	IDR	2026-04-19	53
2924	3	revenue	subscription_revenue	75713000.00	IDR	2026-03-25	53
2925	3	revenue	licensing	159118000.00	IDR	2026-07-23	56
2926	3	expense	office_supplies	21652000.00	IDR	2026-01-21	63
2927	3	expense	training	25700000.00	IDR	2026-07-06	\N
2928	3	expense	training	50858000.00	IDR	2026-02-12	49
2929	3	expense	training	7123000.00	IDR	2026-07-09	60
2930	3	revenue	consulting_income	50150000.00	IDR	2026-05-23	54
2931	3	expense	travel	52442000.00	IDR	2026-02-06	51
2932	3	expense	office_supplies	40940000.00	IDR	2026-05-14	57
2933	3	expense	travel	26373000.00	IDR	2026-06-24	64
2934	3	expense	training	17574000.00	IDR	2026-06-19	49
2935	3	expense	travel	11801000.00	IDR	2026-07-26	64
2936	3	expense	marketing_spend	14935000.00	IDR	2026-03-25	55
2937	3	expense	office_supplies	3049000.00	IDR	2026-07-08	\N
2938	3	expense	travel	40157000.00	IDR	2026-05-18	51
2939	3	expense	software	35820000.00	IDR	2026-04-18	60
2940	3	expense	consulting	26307000.00	IDR	2026-02-27	64
2941	3	expense	training	61956000.00	IDR	2026-01-31	55
2942	3	revenue	client_payment	247449000.00	IDR	2026-03-12	60
2943	3	expense	software	13614000.00	IDR	2026-01-27	\N
2944	3	expense	software	71605000.00	IDR	2026-06-15	57
2945	3	expense	office_supplies	35880000.00	IDR	2026-06-19	49
2946	3	expense	software	76663000.00	IDR	2026-05-24	59
2947	3	expense	marketing_spend	7208000.00	IDR	2026-07-09	\N
2948	3	expense	training	61707000.00	IDR	2026-07-29	60
2949	3	revenue	client_payment	485717000.00	IDR	2026-01-10	61
2950	3	expense	software	76038000.00	IDR	2026-05-08	54
2951	3	revenue	consulting_income	28301000.00	IDR	2026-04-07	51
2952	3	expense	office_supplies	24490000.00	IDR	2026-04-25	62
2953	3	expense	training	19402000.00	IDR	2026-05-29	62
2954	3	expense	travel	37404000.00	IDR	2026-04-21	60
2955	3	expense	software	72670000.00	IDR	2026-02-18	\N
2956	3	expense	marketing_spend	46241000.00	IDR	2026-04-07	\N
2957	3	revenue	consulting_income	337882000.00	IDR	2026-04-23	59
2958	3	expense	marketing_spend	36828000.00	IDR	2026-03-14	49
2959	3	expense	marketing_spend	15174000.00	IDR	2026-04-28	64
2960	3	expense	marketing_spend	60654000.00	IDR	2026-06-21	49
2961	3	expense	software	1301000.00	IDR	2026-07-28	\N
2962	3	expense	consulting	31677000.00	IDR	2026-01-24	53
2963	3	revenue	subscription_revenue	109487000.00	IDR	2026-02-17	56
2964	3	expense	consulting	24991000.00	IDR	2026-06-13	64
2965	3	expense	travel	29925000.00	IDR	2026-04-17	50
2966	3	expense	office_supplies	1912000.00	IDR	2026-05-09	\N
2967	3	expense	consulting	21121000.00	IDR	2026-02-21	\N
2968	3	expense	marketing_spend	59120000.00	IDR	2026-04-18	56
2969	3	expense	consulting	7366000.00	IDR	2026-07-15	62
2970	3	expense	marketing_spend	12888000.00	IDR	2026-03-24	58
2971	3	expense	marketing_spend	34434000.00	IDR	2026-03-21	63
2972	3	expense	software	58330000.00	IDR	2026-01-14	61
2973	3	expense	software	4919000.00	IDR	2026-07-29	\N
2974	3	revenue	consulting_income	474365000.00	IDR	2026-04-29	63
2975	3	revenue	consulting_income	329984000.00	IDR	2026-04-20	63
2976	3	expense	travel	75844000.00	IDR	2026-05-04	61
2977	3	expense	travel	34455000.00	IDR	2026-07-22	59
2978	3	revenue	licensing	496630000.00	IDR	2026-06-02	59
2979	3	revenue	consulting_income	285188000.00	IDR	2026-07-31	\N
2980	3	expense	training	30149000.00	IDR	2026-03-19	53
2981	3	expense	marketing_spend	50017000.00	IDR	2026-04-25	52
2982	3	revenue	licensing	324169000.00	IDR	2026-05-21	56
2983	3	revenue	subscription_revenue	208601000.00	IDR	2026-03-30	\N
2984	3	expense	travel	24433000.00	IDR	2026-05-07	61
2985	3	expense	consulting	23920000.00	IDR	2026-03-31	\N
2986	3	revenue	consulting_income	28161000.00	IDR	2026-03-04	57
2987	3	expense	office_supplies	25257000.00	IDR	2026-06-27	52
2988	3	expense	travel	23288000.00	IDR	2026-07-22	53
2989	3	expense	office_supplies	65791000.00	IDR	2026-05-04	49
2990	3	expense	consulting	76687000.00	IDR	2026-05-28	64
2991	3	expense	training	8669000.00	IDR	2026-06-19	50
2992	3	revenue	consulting_income	351923000.00	IDR	2026-02-16	62
2993	3	revenue	consulting_income	392602000.00	IDR	2026-05-22	59
2994	3	expense	marketing_spend	39704000.00	IDR	2026-03-09	59
2995	3	expense	software	43841000.00	IDR	2026-07-26	55
2996	3	expense	consulting	55649000.00	IDR	2026-02-12	61
2997	3	expense	consulting	75001000.00	IDR	2026-03-01	59
2998	3	expense	travel	73044000.00	IDR	2026-04-19	61
2999	3	expense	consulting	15868000.00	IDR	2026-01-23	49
3000	3	expense	software	63576000.00	IDR	2026-05-20	58
3001	3	revenue	licensing	195697000.00	IDR	2026-01-26	\N
3002	3	expense	office_supplies	77781000.00	IDR	2026-01-05	49
3003	3	expense	travel	4666000.00	IDR	2026-03-25	\N
3004	3	expense	consulting	38383000.00	IDR	2026-02-21	60
3005	3	revenue	licensing	26723000.00	IDR	2026-06-06	\N
3006	3	expense	marketing_spend	78528000.00	IDR	2026-04-06	61
3007	3	expense	training	42699000.00	IDR	2026-01-10	61
3008	3	expense	travel	40477000.00	IDR	2026-02-21	51
3009	3	revenue	subscription_revenue	34615000.00	IDR	2026-03-10	55
3010	3	expense	office_supplies	70014000.00	IDR	2026-02-02	59
3011	3	expense	office_supplies	62504000.00	IDR	2026-05-17	56
3012	3	expense	marketing_spend	74069000.00	IDR	2026-06-26	60
3013	3	expense	software	16281000.00	IDR	2026-04-13	\N
3014	3	revenue	client_payment	135070000.00	IDR	2026-02-20	49
3015	3	revenue	consulting_income	405163000.00	IDR	2026-01-24	60
3016	3	expense	travel	14807000.00	IDR	2026-06-27	64
3017	3	expense	office_supplies	9381000.00	IDR	2026-06-15	58
3018	3	expense	consulting	73364000.00	IDR	2026-03-01	53
3019	3	expense	training	10719000.00	IDR	2026-01-06	\N
3020	3	expense	marketing_spend	62912000.00	IDR	2026-04-15	53
3021	3	expense	office_supplies	5305000.00	IDR	2026-04-19	\N
3022	3	expense	software	20177000.00	IDR	2026-06-20	53
3023	3	expense	travel	9937000.00	IDR	2026-06-30	50
3024	3	expense	software	3718000.00	IDR	2026-02-13	\N
3025	3	expense	consulting	61459000.00	IDR	2026-07-12	\N
3026	3	expense	marketing_spend	11099000.00	IDR	2026-07-22	50
3027	3	expense	software	16457000.00	IDR	2026-05-18	50
3028	3	expense	travel	77234000.00	IDR	2026-03-17	64
3029	3	expense	software	79836000.00	IDR	2026-02-01	60
3030	3	expense	software	9835000.00	IDR	2026-05-01	60
3031	3	expense	software	8484000.00	IDR	2026-05-21	\N
3032	3	expense	software	71656000.00	IDR	2026-04-26	49
3033	3	expense	training	60615000.00	IDR	2026-04-12	50
3034	3	revenue	licensing	100890000.00	IDR	2026-03-28	57
3035	3	expense	travel	70159000.00	IDR	2026-01-22	50
3036	3	expense	office_supplies	40876000.00	IDR	2026-05-22	58
3037	3	expense	consulting	3001000.00	IDR	2026-06-30	\N
3038	3	expense	office_supplies	36992000.00	IDR	2026-04-19	56
3039	3	expense	travel	6044000.00	IDR	2026-01-26	53
3040	3	expense	marketing_spend	9414000.00	IDR	2026-04-11	\N
3041	3	expense	consulting	28159000.00	IDR	2026-06-28	51
3042	3	expense	marketing_spend	5648000.00	IDR	2026-01-14	56
3043	3	expense	software	22096000.00	IDR	2026-05-18	52
3044	3	revenue	licensing	114093000.00	IDR	2026-03-20	\N
3045	3	expense	travel	68235000.00	IDR	2026-06-01	\N
3046	3	revenue	client_payment	38360000.00	IDR	2026-05-20	49
3047	3	expense	training	52497000.00	IDR	2026-03-16	55
3048	3	expense	consulting	57782000.00	IDR	2026-05-15	55
3049	3	revenue	subscription_revenue	172443000.00	IDR	2026-01-17	56
3050	3	expense	training	62780000.00	IDR	2026-01-16	58
3051	3	revenue	licensing	202871000.00	IDR	2026-01-01	58
3052	3	expense	consulting	2805000.00	IDR	2026-04-28	\N
3053	3	expense	travel	29231000.00	IDR	2026-05-02	53
3054	4	revenue	subscription_revenue	119373000.00	IDR	2026-02-07	72
3055	4	expense	marketing_spend	5101000.00	IDR	2026-01-25	71
3056	4	revenue	consulting_income	165127000.00	IDR	2026-05-08	80
3057	4	expense	marketing_spend	62985000.00	IDR	2026-06-15	86
3058	4	revenue	subscription_revenue	251076000.00	IDR	2026-01-26	\N
3059	4	revenue	consulting_income	70793000.00	IDR	2026-07-12	65
3060	4	expense	software	24347000.00	IDR	2026-05-30	82
3061	4	expense	consulting	45194000.00	IDR	2026-03-13	72
3062	4	expense	training	57183000.00	IDR	2026-07-21	67
3063	4	revenue	subscription_revenue	289422000.00	IDR	2026-06-26	82
3064	4	expense	software	34297000.00	IDR	2026-01-10	82
3065	4	expense	travel	41895000.00	IDR	2026-06-11	80
3066	4	revenue	client_payment	455603000.00	IDR	2026-07-16	\N
3067	4	expense	software	14268000.00	IDR	2026-07-05	70
3068	4	expense	office_supplies	50489000.00	IDR	2026-07-29	\N
3069	4	expense	marketing_spend	56187000.00	IDR	2026-04-03	72
3070	4	expense	office_supplies	45325000.00	IDR	2026-03-04	71
3071	4	expense	travel	57900000.00	IDR	2026-04-30	80
3072	4	expense	software	56246000.00	IDR	2026-05-05	79
3073	4	expense	consulting	78784000.00	IDR	2026-01-15	69
3074	4	revenue	subscription_revenue	23408000.00	IDR	2026-04-05	80
3075	4	expense	software	26517000.00	IDR	2026-04-25	86
3076	4	expense	travel	39372000.00	IDR	2026-06-01	73
3077	4	expense	travel	28933000.00	IDR	2026-02-25	81
3078	4	expense	consulting	46324000.00	IDR	2026-06-29	73
3079	4	expense	travel	15210000.00	IDR	2026-07-06	66
3080	4	revenue	licensing	54604000.00	IDR	2026-05-22	86
3081	4	expense	training	57672000.00	IDR	2026-04-21	\N
3082	4	expense	training	68165000.00	IDR	2026-04-07	70
3083	4	expense	consulting	66609000.00	IDR	2026-07-31	68
3084	4	revenue	consulting_income	253063000.00	IDR	2026-07-06	\N
3085	4	expense	marketing_spend	36768000.00	IDR	2026-01-14	65
3086	4	expense	office_supplies	63368000.00	IDR	2026-01-29	78
3087	4	expense	office_supplies	65430000.00	IDR	2026-07-01	67
3088	4	revenue	licensing	460633000.00	IDR	2026-01-14	68
3089	4	revenue	consulting_income	289283000.00	IDR	2026-04-11	83
3090	4	expense	training	31869000.00	IDR	2026-02-18	83
3091	4	expense	office_supplies	41682000.00	IDR	2026-07-09	78
3092	4	expense	consulting	67817000.00	IDR	2026-03-28	85
3093	4	expense	consulting	31386000.00	IDR	2026-02-23	67
3094	4	expense	consulting	47096000.00	IDR	2026-06-29	\N
3095	4	revenue	subscription_revenue	109753000.00	IDR	2026-07-06	\N
3096	4	expense	training	30843000.00	IDR	2026-03-02	84
3097	4	revenue	licensing	318677000.00	IDR	2026-01-12	76
3098	4	expense	software	20757000.00	IDR	2026-05-12	68
3099	4	expense	training	29872000.00	IDR	2026-07-25	73
3100	4	expense	marketing_spend	54015000.00	IDR	2026-05-16	84
3101	4	expense	software	48465000.00	IDR	2026-05-12	76
3102	4	expense	software	73911000.00	IDR	2026-04-07	68
3103	4	expense	software	8467000.00	IDR	2026-01-26	84
3104	4	expense	office_supplies	46666000.00	IDR	2026-07-03	\N
3105	4	revenue	consulting_income	429177000.00	IDR	2026-02-06	\N
3106	4	revenue	consulting_income	498024000.00	IDR	2026-03-09	84
3107	4	expense	travel	18900000.00	IDR	2026-02-25	66
3108	4	expense	marketing_spend	67047000.00	IDR	2026-06-07	66
3109	4	expense	training	54016000.00	IDR	2026-06-30	83
3110	4	expense	consulting	78163000.00	IDR	2026-04-18	71
3111	4	revenue	client_payment	183165000.00	IDR	2026-05-21	\N
3112	4	expense	training	33523000.00	IDR	2026-02-03	70
3113	4	revenue	consulting_income	54436000.00	IDR	2026-02-16	80
3114	4	expense	training	30522000.00	IDR	2026-03-18	84
3115	4	expense	marketing_spend	25327000.00	IDR	2026-04-27	86
3116	4	expense	travel	16545000.00	IDR	2026-03-21	67
3117	4	expense	software	31177000.00	IDR	2026-03-01	76
3118	4	expense	marketing_spend	36554000.00	IDR	2026-01-13	\N
3119	4	revenue	licensing	63371000.00	IDR	2026-04-01	69
3120	4	expense	consulting	41002000.00	IDR	2026-07-01	68
3121	4	expense	marketing_spend	40714000.00	IDR	2026-02-05	80
3122	4	revenue	consulting_income	332458000.00	IDR	2026-05-03	71
3123	4	revenue	client_payment	17643000.00	IDR	2026-02-07	83
3124	4	expense	consulting	45622000.00	IDR	2026-03-25	66
3125	4	expense	consulting	58367000.00	IDR	2026-03-04	65
3126	4	revenue	subscription_revenue	447218000.00	IDR	2026-05-24	70
3127	4	revenue	client_payment	165806000.00	IDR	2026-03-17	72
3128	4	expense	marketing_spend	78176000.00	IDR	2026-05-05	65
3129	4	expense	travel	78045000.00	IDR	2026-04-12	81
3130	4	expense	training	61704000.00	IDR	2026-03-12	81
3131	4	expense	marketing_spend	55399000.00	IDR	2026-03-11	70
3132	4	expense	travel	12383000.00	IDR	2026-01-21	73
3133	4	expense	travel	63625000.00	IDR	2026-07-13	85
3134	4	expense	consulting	25638000.00	IDR	2026-05-29	86
3135	4	revenue	client_payment	144461000.00	IDR	2026-03-11	85
3136	4	expense	office_supplies	77138000.00	IDR	2026-01-20	85
3137	4	expense	software	25335000.00	IDR	2026-03-28	86
3138	4	expense	training	49828000.00	IDR	2026-05-28	73
3139	4	expense	training	30188000.00	IDR	2026-02-15	66
3140	4	expense	office_supplies	9176000.00	IDR	2026-04-17	70
3141	4	expense	consulting	78231000.00	IDR	2026-05-13	86
3142	4	expense	consulting	48574000.00	IDR	2026-07-01	83
3143	4	revenue	client_payment	477373000.00	IDR	2026-06-09	82
3144	4	expense	training	39214000.00	IDR	2026-01-11	69
3145	4	revenue	licensing	143876000.00	IDR	2026-05-22	68
3146	4	expense	consulting	78576000.00	IDR	2026-06-22	71
3147	4	expense	travel	45223000.00	IDR	2026-07-24	78
3148	4	expense	travel	15980000.00	IDR	2026-03-25	71
3149	4	revenue	client_payment	418758000.00	IDR	2026-03-03	67
3150	4	expense	office_supplies	52118000.00	IDR	2026-01-06	85
3151	4	expense	marketing_spend	52468000.00	IDR	2026-07-29	84
3152	4	expense	consulting	72278000.00	IDR	2026-04-16	\N
3153	4	expense	marketing_spend	14688000.00	IDR	2026-07-13	71
3154	4	revenue	consulting_income	138885000.00	IDR	2026-07-01	71
3155	4	expense	travel	17166000.00	IDR	2026-05-07	79
3156	4	revenue	subscription_revenue	136538000.00	IDR	2026-01-10	85
3157	4	revenue	subscription_revenue	251998000.00	IDR	2026-02-07	73
3158	4	expense	consulting	62648000.00	IDR	2026-02-13	65
3159	4	expense	training	66225000.00	IDR	2026-04-11	69
3160	4	expense	marketing_spend	50296000.00	IDR	2026-01-10	79
3161	4	revenue	consulting_income	135894000.00	IDR	2026-01-10	65
3162	4	expense	consulting	26080000.00	IDR	2026-01-23	69
3163	4	expense	training	55407000.00	IDR	2026-01-01	85
3164	4	expense	training	61061000.00	IDR	2026-02-06	78
3165	4	revenue	client_payment	62335000.00	IDR	2026-05-08	\N
3166	4	expense	training	4050000.00	IDR	2026-07-04	\N
3167	4	expense	consulting	67151000.00	IDR	2026-01-27	68
3168	4	expense	marketing_spend	33493000.00	IDR	2026-03-10	83
3169	4	expense	marketing_spend	44087000.00	IDR	2026-02-23	69
3170	4	expense	software	70272000.00	IDR	2026-01-05	83
3171	4	expense	consulting	5451000.00	IDR	2026-06-30	86
3172	4	revenue	subscription_revenue	271629000.00	IDR	2026-04-18	69
3173	4	revenue	subscription_revenue	40428000.00	IDR	2026-06-22	80
3174	4	expense	training	14267000.00	IDR	2026-01-13	83
3175	4	revenue	consulting_income	239991000.00	IDR	2026-07-13	68
3176	4	expense	office_supplies	61973000.00	IDR	2026-06-29	79
3177	4	revenue	subscription_revenue	190502000.00	IDR	2026-01-15	85
3178	4	expense	office_supplies	18180000.00	IDR	2026-01-24	73
3179	4	expense	travel	72448000.00	IDR	2026-03-29	\N
3180	4	expense	consulting	20881000.00	IDR	2026-04-20	84
3181	4	revenue	client_payment	326009000.00	IDR	2026-06-20	\N
3182	4	expense	marketing_spend	14147000.00	IDR	2026-06-15	\N
3183	4	revenue	subscription_revenue	462700000.00	IDR	2026-04-18	80
3184	4	expense	travel	25296000.00	IDR	2026-03-09	73
3185	4	expense	consulting	20135000.00	IDR	2026-02-14	85
3186	4	revenue	licensing	324681000.00	IDR	2026-05-30	79
3187	4	expense	software	55114000.00	IDR	2026-03-13	86
3188	4	expense	office_supplies	27443000.00	IDR	2026-02-18	67
3189	4	expense	training	74357000.00	IDR	2026-07-09	65
3190	4	expense	training	75534000.00	IDR	2026-05-06	\N
3191	4	expense	training	30119000.00	IDR	2026-02-14	83
3192	4	revenue	subscription_revenue	74268000.00	IDR	2026-03-15	\N
3193	4	expense	travel	36700000.00	IDR	2026-01-05	78
3194	4	expense	office_supplies	61133000.00	IDR	2026-02-28	68
3195	4	expense	software	27522000.00	IDR	2026-05-20	69
3196	4	expense	marketing_spend	21901000.00	IDR	2026-07-19	72
3197	4	expense	consulting	20220000.00	IDR	2026-06-10	72
3198	4	revenue	client_payment	256408000.00	IDR	2026-04-22	68
3199	4	expense	consulting	5814000.00	IDR	2026-02-15	83
3200	4	revenue	consulting_income	190101000.00	IDR	2026-03-07	69
3201	4	expense	consulting	42345000.00	IDR	2026-04-16	71
3202	4	expense	travel	38466000.00	IDR	2026-01-10	82
3203	4	expense	consulting	71755000.00	IDR	2026-03-14	81
3204	4	expense	office_supplies	29676000.00	IDR	2026-05-09	79
3205	4	revenue	consulting_income	100802000.00	IDR	2026-07-21	70
3206	4	expense	travel	60124000.00	IDR	2026-05-28	\N
3207	4	revenue	licensing	31055000.00	IDR	2026-01-08	84
3208	4	revenue	subscription_revenue	109703000.00	IDR	2026-03-08	85
3209	4	expense	training	66799000.00	IDR	2026-07-05	69
3210	4	expense	training	54013000.00	IDR	2026-01-18	66
3211	4	expense	office_supplies	77963000.00	IDR	2026-07-25	71
3212	4	expense	training	70265000.00	IDR	2026-06-01	82
3213	4	expense	consulting	20778000.00	IDR	2026-06-11	82
3214	4	expense	office_supplies	586000.00	IDR	2026-01-03	\N
3215	4	revenue	consulting_income	81001000.00	IDR	2026-01-25	\N
3216	4	revenue	client_payment	158601000.00	IDR	2026-03-03	72
3217	4	revenue	licensing	424082000.00	IDR	2026-05-01	73
3218	4	expense	software	52534000.00	IDR	2026-04-09	\N
3219	4	expense	software	76835000.00	IDR	2026-07-21	\N
3220	4	expense	training	65725000.00	IDR	2026-04-11	\N
3221	4	expense	training	62401000.00	IDR	2026-05-01	70
3222	4	expense	marketing_spend	72066000.00	IDR	2026-03-21	72
3223	4	revenue	consulting_income	427318000.00	IDR	2026-07-27	\N
3224	4	expense	consulting	10070000.00	IDR	2026-03-24	72
3225	4	expense	training	27979000.00	IDR	2026-04-11	71
3226	4	expense	office_supplies	51763000.00	IDR	2026-07-16	86
3227	4	revenue	licensing	255580000.00	IDR	2026-02-13	71
3228	4	expense	training	63083000.00	IDR	2026-06-21	84
3229	4	expense	marketing_spend	43243000.00	IDR	2026-03-01	\N
3230	4	expense	consulting	22950000.00	IDR	2026-02-20	83
3231	4	revenue	subscription_revenue	291352000.00	IDR	2026-07-06	66
3232	4	revenue	client_payment	134520000.00	IDR	2026-03-20	\N
3233	4	expense	office_supplies	19555000.00	IDR	2026-05-05	76
3234	4	expense	marketing_spend	12976000.00	IDR	2026-02-01	\N
3235	4	revenue	subscription_revenue	197072000.00	IDR	2026-05-06	\N
3236	4	revenue	subscription_revenue	389150000.00	IDR	2026-03-21	79
3237	4	expense	travel	59743000.00	IDR	2026-05-16	72
3238	4	expense	training	24834000.00	IDR	2026-07-20	68
3239	4	expense	software	59595000.00	IDR	2026-07-23	67
3240	4	expense	marketing_spend	16163000.00	IDR	2026-02-17	80
3241	4	expense	travel	41842000.00	IDR	2026-02-13	\N
3242	4	expense	marketing_spend	73340000.00	IDR	2026-05-01	70
3243	4	expense	marketing_spend	8055000.00	IDR	2026-06-13	66
3244	4	expense	marketing_spend	24153000.00	IDR	2026-02-08	\N
3245	4	revenue	client_payment	22015000.00	IDR	2026-07-16	\N
3246	4	expense	training	68668000.00	IDR	2026-07-23	\N
3247	4	expense	training	42261000.00	IDR	2026-01-23	\N
3248	4	revenue	subscription_revenue	276192000.00	IDR	2026-03-23	85
3249	4	expense	consulting	69034000.00	IDR	2026-06-09	71
3250	4	revenue	licensing	150436000.00	IDR	2026-04-16	69
3251	4	expense	software	26668000.00	IDR	2026-02-14	81
3252	4	expense	software	66157000.00	IDR	2026-05-23	82
3253	4	expense	consulting	60192000.00	IDR	2026-04-08	72
3254	4	expense	marketing_spend	43088000.00	IDR	2026-06-01	67
3255	4	revenue	client_payment	361623000.00	IDR	2026-06-08	70
3256	4	expense	marketing_spend	31914000.00	IDR	2026-06-21	80
3257	4	expense	travel	37221000.00	IDR	2026-06-18	79
3258	4	expense	software	29668000.00	IDR	2026-06-02	67
3259	4	revenue	licensing	494781000.00	IDR	2026-06-14	81
3260	4	expense	software	667000.00	IDR	2026-07-15	\N
3261	4	expense	software	67741000.00	IDR	2026-04-24	\N
3262	4	expense	training	11059000.00	IDR	2026-02-04	70
3263	4	expense	software	66385000.00	IDR	2026-05-22	\N
3264	4	revenue	licensing	62240000.00	IDR	2026-02-25	\N
3265	4	expense	training	52226000.00	IDR	2026-03-10	72
3266	4	expense	consulting	63733000.00	IDR	2026-07-06	79
3267	4	expense	consulting	14841000.00	IDR	2026-05-18	\N
3268	4	expense	marketing_spend	62243000.00	IDR	2026-03-05	76
3269	4	expense	office_supplies	33963000.00	IDR	2026-01-04	67
3270	4	expense	software	48989000.00	IDR	2026-01-09	\N
3271	4	revenue	subscription_revenue	306533000.00	IDR	2026-01-21	84
3272	4	expense	office_supplies	42049000.00	IDR	2026-03-17	69
3273	4	revenue	client_payment	416146000.00	IDR	2026-04-29	71
3274	4	expense	training	68642000.00	IDR	2026-06-27	85
3275	4	revenue	consulting_income	37132000.00	IDR	2026-01-11	71
3276	4	expense	marketing_spend	36200000.00	IDR	2026-05-20	73
3277	4	expense	office_supplies	41440000.00	IDR	2026-04-02	69
3278	4	expense	travel	25044000.00	IDR	2026-01-18	76
3279	4	expense	office_supplies	11739000.00	IDR	2026-01-08	81
3280	4	expense	training	33838000.00	IDR	2026-03-01	79
3281	4	expense	marketing_spend	43823000.00	IDR	2026-05-22	70
3282	4	revenue	licensing	289244000.00	IDR	2026-02-19	67
3283	4	expense	office_supplies	3849000.00	IDR	2026-01-17	\N
3284	4	revenue	subscription_revenue	150942000.00	IDR	2026-02-28	79
3285	4	revenue	consulting_income	385289000.00	IDR	2026-05-24	80
3286	4	expense	marketing_spend	67174000.00	IDR	2026-07-28	73
3287	4	expense	software	15697000.00	IDR	2026-04-03	83
3288	4	expense	training	68267000.00	IDR	2026-02-08	79
3289	4	expense	marketing_spend	50740000.00	IDR	2026-01-23	70
3290	4	revenue	licensing	256132000.00	IDR	2026-07-30	85
3291	4	expense	travel	50617000.00	IDR	2026-02-18	80
3292	5	expense	software	24779000.00	IDR	2026-03-11	92
3293	5	expense	software	35425000.00	IDR	2026-04-05	105
3294	5	expense	travel	30119000.00	IDR	2026-05-04	89
3295	5	expense	consulting	1763000.00	IDR	2026-01-01	\N
3296	5	revenue	client_payment	423622000.00	IDR	2026-07-17	\N
3297	5	expense	marketing_spend	23177000.00	IDR	2026-06-13	106
3298	5	expense	travel	7508000.00	IDR	2026-03-15	108
3299	5	revenue	client_payment	484290000.00	IDR	2026-01-04	92
3300	5	revenue	client_payment	158756000.00	IDR	2026-04-15	97
3301	5	expense	marketing_spend	53617000.00	IDR	2026-01-10	88
3302	5	expense	consulting	20911000.00	IDR	2026-03-29	103
3303	5	expense	marketing_spend	71313000.00	IDR	2026-06-07	111
3304	5	expense	travel	33443000.00	IDR	2026-07-11	\N
3305	5	expense	marketing_spend	42910000.00	IDR	2026-04-22	91
3306	5	expense	marketing_spend	67094000.00	IDR	2026-02-06	94
3307	5	expense	marketing_spend	74234000.00	IDR	2026-02-16	90
3308	5	expense	training	27900000.00	IDR	2026-07-24	94
3310	5	expense	software	59014000.00	IDR	2026-06-16	90
3311	5	revenue	licensing	247790000.00	IDR	2026-03-13	110
3312	5	expense	training	30475000.00	IDR	2026-02-15	\N
3313	5	expense	office_supplies	78780000.00	IDR	2026-06-30	\N
3314	5	expense	consulting	5956000.00	IDR	2026-05-02	102
3315	5	expense	office_supplies	79343000.00	IDR	2026-05-15	97
3316	5	expense	training	74886000.00	IDR	2026-02-08	96
3317	5	expense	office_supplies	48012000.00	IDR	2026-06-19	111
3318	5	expense	software	28024000.00	IDR	2026-05-01	96
3319	5	expense	software	73548000.00	IDR	2026-03-03	108
3320	5	expense	software	67486000.00	IDR	2026-03-31	\N
3321	5	expense	consulting	17602000.00	IDR	2026-07-27	111
3322	5	expense	marketing_spend	67753000.00	IDR	2026-02-15	\N
3323	5	expense	software	45801000.00	IDR	2026-06-21	92
3324	5	expense	training	36103000.00	IDR	2026-04-05	97
3325	5	expense	consulting	36743000.00	IDR	2026-06-24	91
3326	5	expense	office_supplies	57182000.00	IDR	2026-05-14	91
3327	5	expense	marketing_spend	69179000.00	IDR	2026-01-18	\N
3328	5	expense	consulting	62858000.00	IDR	2026-05-30	\N
3329	5	expense	marketing_spend	57768000.00	IDR	2026-03-23	\N
3330	5	revenue	consulting_income	192597000.00	IDR	2026-04-03	103
3331	5	expense	office_supplies	26501000.00	IDR	2026-01-07	106
3332	5	revenue	licensing	101190000.00	IDR	2026-06-05	97
3333	5	expense	training	7297000.00	IDR	2026-05-26	111
3334	5	revenue	client_payment	352888000.00	IDR	2026-05-31	104
3335	5	revenue	licensing	121697000.00	IDR	2026-02-24	89
3336	5	revenue	consulting_income	58904000.00	IDR	2026-04-05	97
3337	5	expense	marketing_spend	31922000.00	IDR	2026-04-09	88
3338	5	expense	marketing_spend	16081000.00	IDR	2026-03-22	105
3339	5	expense	software	54844000.00	IDR	2026-01-12	88
3340	5	revenue	subscription_revenue	128386000.00	IDR	2026-05-02	93
3341	5	revenue	consulting_income	408588000.00	IDR	2026-03-06	106
3342	5	revenue	consulting_income	94538000.00	IDR	2026-05-24	111
3343	5	expense	office_supplies	11592000.00	IDR	2026-02-23	102
3344	5	revenue	subscription_revenue	40336000.00	IDR	2026-01-05	110
3345	5	revenue	licensing	11071000.00	IDR	2026-04-02	\N
3346	5	expense	consulting	34714000.00	IDR	2026-04-04	108
3347	5	expense	office_supplies	4898000.00	IDR	2026-04-08	\N
3348	5	expense	training	2487000.00	IDR	2026-04-28	\N
3349	5	expense	consulting	9121000.00	IDR	2026-01-13	106
3350	5	revenue	consulting_income	460102000.00	IDR	2026-02-03	105
3351	5	expense	office_supplies	51496000.00	IDR	2026-03-30	\N
3352	5	revenue	licensing	18306000.00	IDR	2026-03-25	97
3353	5	expense	travel	31238000.00	IDR	2026-03-16	108
3354	5	revenue	consulting_income	467006000.00	IDR	2026-03-06	108
3355	5	expense	office_supplies	2810000.00	IDR	2026-05-22	\N
3356	5	expense	software	44445000.00	IDR	2026-05-05	93
3357	5	revenue	client_payment	223443000.00	IDR	2026-01-04	99
3358	5	revenue	consulting_income	80387000.00	IDR	2026-04-08	111
3359	5	revenue	consulting_income	477151000.00	IDR	2026-06-30	102
3360	5	expense	marketing_spend	60667000.00	IDR	2026-01-06	95
3361	5	expense	software	38276000.00	IDR	2026-05-30	89
3362	5	expense	software	11078000.00	IDR	2026-03-11	110
3363	5	revenue	client_payment	101575000.00	IDR	2026-05-07	110
3364	5	expense	consulting	16317000.00	IDR	2026-05-09	102
3365	5	revenue	subscription_revenue	12742000.00	IDR	2026-06-11	104
3366	5	expense	marketing_spend	74869000.00	IDR	2026-01-11	91
3367	5	expense	office_supplies	59623000.00	IDR	2026-01-07	111
3368	5	expense	software	42854000.00	IDR	2026-04-10	91
3369	5	expense	travel	7988000.00	IDR	2026-04-13	103
3370	5	expense	marketing_spend	57590000.00	IDR	2026-02-13	108
3371	5	expense	software	8725000.00	IDR	2026-04-13	89
3372	5	expense	training	21983000.00	IDR	2026-03-01	104
3373	5	expense	software	3143000.00	IDR	2026-01-25	\N
3374	5	expense	office_supplies	37440000.00	IDR	2026-07-23	95
3375	5	expense	consulting	45150000.00	IDR	2026-05-08	94
3376	5	expense	consulting	58919000.00	IDR	2026-03-25	88
3377	5	expense	office_supplies	69602000.00	IDR	2026-01-25	105
3378	5	expense	consulting	28303000.00	IDR	2026-07-02	90
3379	5	expense	marketing_spend	48702000.00	IDR	2026-07-14	104
3380	5	revenue	consulting_income	485984000.00	IDR	2026-03-30	\N
3381	5	revenue	client_payment	445943000.00	IDR	2026-05-04	102
3382	5	expense	software	44606000.00	IDR	2026-01-15	102
3383	5	expense	travel	27061000.00	IDR	2026-03-10	91
3384	5	expense	marketing_spend	6264000.00	IDR	2026-02-13	110
3385	5	expense	office_supplies	19279000.00	IDR	2026-04-24	91
3386	5	expense	consulting	79563000.00	IDR	2026-01-23	94
3387	5	revenue	client_payment	354113000.00	IDR	2026-02-23	110
3388	5	expense	software	18755000.00	IDR	2026-04-07	106
3389	5	expense	travel	37684000.00	IDR	2026-03-09	105
3390	5	expense	travel	43333000.00	IDR	2026-03-23	92
3391	5	expense	travel	70104000.00	IDR	2026-06-03	93
3392	5	expense	consulting	4115000.00	IDR	2026-06-16	\N
3393	5	expense	training	14522000.00	IDR	2026-07-07	\N
3394	5	expense	training	48732000.00	IDR	2026-07-16	92
3395	5	expense	office_supplies	18524000.00	IDR	2026-01-08	95
3396	5	expense	travel	31447000.00	IDR	2026-04-29	92
3397	5	expense	marketing_spend	10191000.00	IDR	2026-06-08	\N
3398	5	revenue	licensing	305320000.00	IDR	2026-04-21	\N
3399	5	expense	travel	40181000.00	IDR	2026-03-26	99
3400	5	expense	consulting	62289000.00	IDR	2026-06-30	100
3401	5	expense	software	74229000.00	IDR	2026-01-18	102
3402	5	expense	marketing_spend	69684000.00	IDR	2026-01-09	91
3403	5	revenue	subscription_revenue	95710000.00	IDR	2026-02-01	\N
3404	5	expense	office_supplies	31477000.00	IDR	2026-04-29	97
3405	5	revenue	consulting_income	19368000.00	IDR	2026-03-14	95
3406	5	expense	office_supplies	1518000.00	IDR	2026-01-04	\N
3407	5	expense	marketing_spend	5325000.00	IDR	2026-02-28	104
3408	5	revenue	subscription_revenue	250807000.00	IDR	2026-05-13	89
3409	5	revenue	licensing	238639000.00	IDR	2026-03-01	\N
3410	5	expense	marketing_spend	68177000.00	IDR	2026-07-18	91
3411	5	expense	marketing_spend	30589000.00	IDR	2026-04-08	\N
3412	5	expense	training	17180000.00	IDR	2026-03-29	95
3413	5	revenue	subscription_revenue	175507000.00	IDR	2026-04-14	95
3414	5	expense	marketing_spend	76069000.00	IDR	2026-01-07	105
3415	5	expense	marketing_spend	65370000.00	IDR	2026-05-30	\N
3416	5	expense	training	39728000.00	IDR	2026-01-27	110
3417	5	expense	consulting	57256000.00	IDR	2026-02-14	94
3418	5	expense	consulting	10999000.00	IDR	2026-03-08	106
3419	5	expense	travel	12418000.00	IDR	2026-06-19	95
3420	5	expense	consulting	20767000.00	IDR	2026-03-19	\N
3421	5	expense	travel	24093000.00	IDR	2026-01-02	93
3422	5	expense	consulting	77769000.00	IDR	2026-01-14	\N
3423	5	revenue	client_payment	363391000.00	IDR	2026-06-19	107
3424	5	expense	software	72299000.00	IDR	2026-02-15	\N
3425	5	expense	marketing_spend	31895000.00	IDR	2026-04-06	90
3426	5	expense	office_supplies	50282000.00	IDR	2026-06-28	105
3427	5	revenue	subscription_revenue	110630000.00	IDR	2026-02-01	110
3428	5	expense	office_supplies	28415000.00	IDR	2026-03-07	107
3429	5	expense	training	20280000.00	IDR	2026-03-26	90
3430	5	expense	office_supplies	48752000.00	IDR	2026-05-23	93
3431	5	expense	software	38965000.00	IDR	2026-04-27	103
3432	5	expense	marketing_spend	63142000.00	IDR	2026-06-27	\N
3433	5	expense	travel	37625000.00	IDR	2026-01-23	103
3434	5	revenue	client_payment	276058000.00	IDR	2026-07-27	88
3435	5	revenue	licensing	341072000.00	IDR	2026-06-21	92
3436	5	expense	software	54439000.00	IDR	2026-02-01	95
3437	5	expense	office_supplies	56001000.00	IDR	2026-07-24	107
3438	5	expense	office_supplies	54764000.00	IDR	2026-02-22	88
3439	5	revenue	subscription_revenue	235982000.00	IDR	2026-03-10	102
3440	5	expense	office_supplies	40281000.00	IDR	2026-01-16	97
3441	5	expense	consulting	32193000.00	IDR	2026-06-03	107
3442	5	expense	software	7745000.00	IDR	2026-03-17	\N
3443	5	revenue	consulting_income	39993000.00	IDR	2026-05-09	92
3444	5	expense	office_supplies	11047000.00	IDR	2026-05-29	102
3445	5	expense	marketing_spend	29191000.00	IDR	2026-07-28	107
3446	5	expense	marketing_spend	46940000.00	IDR	2026-07-26	107
3447	5	expense	software	59680000.00	IDR	2026-06-16	94
3448	5	revenue	client_payment	355672000.00	IDR	2026-02-10	107
3449	5	expense	software	24154000.00	IDR	2026-01-17	90
3450	5	expense	travel	40844000.00	IDR	2026-04-11	99
3451	5	revenue	licensing	330729000.00	IDR	2026-07-01	90
3452	5	expense	marketing_spend	69584000.00	IDR	2026-07-06	103
3453	5	revenue	client_payment	38230000.00	IDR	2026-06-15	90
3454	5	expense	training	57706000.00	IDR	2026-06-14	\N
3455	5	revenue	licensing	180212000.00	IDR	2026-05-24	92
3456	5	expense	office_supplies	24949000.00	IDR	2026-02-17	111
3457	5	expense	consulting	25619000.00	IDR	2026-05-11	105
3458	5	expense	software	56237000.00	IDR	2026-04-02	106
3459	5	expense	software	8971000.00	IDR	2026-03-29	\N
3460	5	expense	consulting	19093000.00	IDR	2026-05-17	105
3461	5	expense	marketing_spend	48018000.00	IDR	2026-01-21	88
3462	5	revenue	client_payment	439454000.00	IDR	2026-01-29	93
3463	5	expense	office_supplies	9893000.00	IDR	2026-06-14	95
3464	5	expense	training	75906000.00	IDR	2026-07-05	95
3465	5	expense	travel	15865000.00	IDR	2026-06-24	99
3466	5	expense	travel	15583000.00	IDR	2026-07-16	98
3467	5	revenue	licensing	12042000.00	IDR	2026-01-17	88
3468	5	expense	consulting	45486000.00	IDR	2026-03-26	92
3469	5	expense	training	56030000.00	IDR	2026-03-24	105
3470	5	expense	software	25602000.00	IDR	2026-06-17	110
3471	5	expense	consulting	79174000.00	IDR	2026-03-23	98
3472	5	expense	marketing_spend	33804000.00	IDR	2026-02-25	95
3473	5	revenue	licensing	268280000.00	IDR	2026-06-26	\N
3474	5	expense	consulting	70093000.00	IDR	2026-01-09	96
3475	5	expense	consulting	26166000.00	IDR	2026-07-22	108
3476	5	expense	marketing_spend	17065000.00	IDR	2026-05-02	104
3477	5	revenue	client_payment	133181000.00	IDR	2026-06-03	105
3478	5	revenue	subscription_revenue	247787000.00	IDR	2026-03-09	93
3479	5	expense	training	21016000.00	IDR	2026-07-02	89
3480	5	expense	consulting	27699000.00	IDR	2026-04-07	88
3481	5	expense	travel	47651000.00	IDR	2026-07-02	110
3482	5	expense	marketing_spend	10288000.00	IDR	2026-04-20	94
3483	5	expense	office_supplies	41746000.00	IDR	2026-02-05	91
3484	5	expense	travel	11600000.00	IDR	2026-05-03	110
3485	5	revenue	licensing	425046000.00	IDR	2026-06-12	97
3486	5	revenue	licensing	140568000.00	IDR	2026-07-19	97
3487	5	expense	software	68337000.00	IDR	2026-03-13	104
3488	5	expense	marketing_spend	46821000.00	IDR	2026-05-07	105
3489	5	expense	training	75437000.00	IDR	2026-01-18	94
3490	5	revenue	subscription_revenue	83298000.00	IDR	2026-03-08	107
3491	5	expense	marketing_spend	50154000.00	IDR	2026-07-11	\N
3492	5	expense	marketing_spend	76274000.00	IDR	2026-05-15	106
3493	5	revenue	consulting_income	127478000.00	IDR	2026-04-02	\N
3494	5	expense	travel	17484000.00	IDR	2026-07-07	99
3495	5	expense	marketing_spend	8840000.00	IDR	2026-05-02	99
3496	5	revenue	client_payment	59638000.00	IDR	2026-07-24	91
3497	5	revenue	client_payment	318589000.00	IDR	2026-03-02	94
3498	5	revenue	consulting_income	117774000.00	IDR	2026-07-12	95
3499	5	expense	consulting	74197000.00	IDR	2026-02-28	106
3500	5	expense	consulting	21656000.00	IDR	2026-07-31	94
3501	5	revenue	client_payment	280077000.00	IDR	2026-01-25	105
3502	5	expense	marketing_spend	35189000.00	IDR	2026-01-15	103
3503	5	expense	marketing_spend	64836000.00	IDR	2026-03-30	106
3504	5	expense	consulting	4531000.00	IDR	2026-01-17	\N
3505	5	revenue	client_payment	267843000.00	IDR	2026-01-24	102
3506	5	expense	office_supplies	11106000.00	IDR	2026-04-13	100
3507	5	expense	software	53497000.00	IDR	2026-01-17	90
3508	5	expense	marketing_spend	72497000.00	IDR	2026-04-21	88
\.


--
-- Name: budgets_budget_id_seq; Type: SEQUENCE SET; Schema: texttosql; Owner: -
--

SELECT pg_catalog.setval('texttosql.budgets_budget_id_seq', 245, true);


--
-- Name: departments_department_id_seq; Type: SEQUENCE SET; Schema: texttosql; Owner: -
--

SELECT pg_catalog.setval('texttosql.departments_department_id_seq', 5, true);


--
-- Name: employees_employee_id_seq; Type: SEQUENCE SET; Schema: texttosql; Owner: -
--

SELECT pg_catalog.setval('texttosql.employees_employee_id_seq', 112, true);


--
-- Name: revenue_targets_target_id_seq; Type: SEQUENCE SET; Schema: texttosql; Owner: -
--

SELECT pg_catalog.setval('texttosql.revenue_targets_target_id_seq', 75, true);


--
-- Name: transactions_transaction_id_seq; Type: SEQUENCE SET; Schema: texttosql; Owner: -
--

SELECT pg_catalog.setval('texttosql.transactions_transaction_id_seq', 3508, true);


--
-- Name: budgets budgets_department_id_fiscal_year_fiscal_quarter_budget_cat_key; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.budgets
    ADD CONSTRAINT budgets_department_id_fiscal_year_fiscal_quarter_budget_cat_key UNIQUE (department_id, fiscal_year, fiscal_quarter, budget_category);


--
-- Name: budgets budgets_pkey; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.budgets
    ADD CONSTRAINT budgets_pkey PRIMARY KEY (budget_id);


--
-- Name: departments departments_cost_center_code_key; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.departments
    ADD CONSTRAINT departments_cost_center_code_key UNIQUE (cost_center_code);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (department_id);


--
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- Name: revenue_targets revenue_targets_department_id_fiscal_year_fiscal_quarter_key; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.revenue_targets
    ADD CONSTRAINT revenue_targets_department_id_fiscal_year_fiscal_quarter_key UNIQUE (department_id, fiscal_year, fiscal_quarter);


--
-- Name: revenue_targets revenue_targets_pkey; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.revenue_targets
    ADD CONSTRAINT revenue_targets_pkey PRIMARY KEY (target_id);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (transaction_id);


--
-- Name: idx_budgets_dept_period; Type: INDEX; Schema: texttosql; Owner: -
--

CREATE INDEX idx_budgets_dept_period ON texttosql.budgets USING btree (department_id, fiscal_year, fiscal_quarter);


--
-- Name: idx_employees_dept; Type: INDEX; Schema: texttosql; Owner: -
--

CREATE INDEX idx_employees_dept ON texttosql.employees USING btree (department_id);


--
-- Name: idx_revenue_dept_period; Type: INDEX; Schema: texttosql; Owner: -
--

CREATE INDEX idx_revenue_dept_period ON texttosql.revenue_targets USING btree (department_id, fiscal_year, fiscal_quarter);


--
-- Name: idx_transactions_date; Type: INDEX; Schema: texttosql; Owner: -
--

CREATE INDEX idx_transactions_date ON texttosql.transactions USING btree (transaction_date);


--
-- Name: idx_transactions_dept; Type: INDEX; Schema: texttosql; Owner: -
--

CREATE INDEX idx_transactions_dept ON texttosql.transactions USING btree (department_id);


--
-- Name: budgets budgets_department_id_fkey; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.budgets
    ADD CONSTRAINT budgets_department_id_fkey FOREIGN KEY (department_id) REFERENCES texttosql.departments(department_id);


--
-- Name: employees employees_department_id_fkey; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.employees
    ADD CONSTRAINT employees_department_id_fkey FOREIGN KEY (department_id) REFERENCES texttosql.departments(department_id);


--
-- Name: departments fk_dept_head; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.departments
    ADD CONSTRAINT fk_dept_head FOREIGN KEY (head_employee_id) REFERENCES texttosql.employees(employee_id);


--
-- Name: revenue_targets revenue_targets_department_id_fkey; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.revenue_targets
    ADD CONSTRAINT revenue_targets_department_id_fkey FOREIGN KEY (department_id) REFERENCES texttosql.departments(department_id);


--
-- Name: transactions transactions_approved_by_employee_id_fkey; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.transactions
    ADD CONSTRAINT transactions_approved_by_employee_id_fkey FOREIGN KEY (approved_by_employee_id) REFERENCES texttosql.employees(employee_id);


--
-- Name: transactions transactions_department_id_fkey; Type: FK CONSTRAINT; Schema: texttosql; Owner: -
--

ALTER TABLE ONLY texttosql.transactions
    ADD CONSTRAINT transactions_department_id_fkey FOREIGN KEY (department_id) REFERENCES texttosql.departments(department_id);


--
-- PostgreSQL database dump complete
--

\unrestrict 1zjHndfrI84jYlYVRiTkOlgeXVjUOcPq5uKueZc17WhI5rf5cKJkEeHuaaqa3Zr

