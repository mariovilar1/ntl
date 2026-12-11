# National Tossit League (NTL)

Liga de Tossit de la oficina: 6 jugadores, a ida y vuelta en 10 jornadas (dos partidos contra cada rival), partidos al mejor de 3 sets y playoffs al mejor de 5.

**Web:** https://mariovilar1.github.io/ntl/

## Cómo funciona

- `index.html`: la aplicación (clasificación, calendario, resultados por jornada y playoffs).
- `config.js`: URL y clave publicable (sb_publishable_...) del proyecto de Supabase.
- `supabase/schema.sql`: tablas y funciones de la base de datos.

Los resultados se guardan en Supabase. Las tablas no se pueden leer directamente: la página llama a las funciones `ntl_load` y `ntl_save`, que comprueban usuario y contraseña en el servidor.

## Cambiar la contraseña

En el editor SQL de Supabase:

```sql
update ntl_auth set pw_hash = crypt('NUEVA_CONTRASEÑA', gen_salt('bf')) where username = 'NTL';
```
