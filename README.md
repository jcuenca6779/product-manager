# Product Manager
Actividad individual de Programación Web — Svelte 5, SvelteKit, JavaScript, Bootstrap 5 y Supabase.

## Configuración
1. Crea un proyecto en https://supabase.com/dashboard.
2. Abre SQL Editor > New query, copia `supabase.sql` y pulsa Run una vez. Si ya existe la tabla, revisa sus columnas y políticas antes de modificarla; el script está pensado para una tabla nueva.
3. En Connect o en la configuración de API del proyecto copia Project URL y la clave publishable (o anon legacy). Nunca uses secret ni service_role.
4. Copia `.env.example` como `.env` y sustituye los dos valores. En PowerShell: `Copy-Item .env.example .env`.
5. En Authentication > URL Configuration configura Site URL `http://localhost:5173` y añade `http://localhost:5173` a Redirect URLs. Si usas otro puerto, ajusta la URL.
6. Desde la carpeta del proyecto ejecuta `npm install` y `npm run dev`. Abre la dirección indicada. Recomendado Node.js 22.12 o superior (LTS).
7. Registra una cuenta. Si la confirmación de correo está activa, confirma el enlace recibido antes de iniciar sesión. Para pruebas locales también puedes desactivar temporalmente Confirm email en Authentication > Sign In / Providers > Email; en producción mantenla activa.

## Pruebas y evidencias
- Captura 1: formulario de registro y mensaje de registro.
- Captura 2: usuario creado en Authentication > Users.
- Captura 3: sesión iniciada y formulario de productos visible.
- Registra manualmente tres productos: Mouse inalámbrico (Tecnología, 15.50, stock 10, descripción Mouse USB); Camiseta básica (Ropa, 12, stock 20, descripción Camiseta de algodón); Lámpara LED (Hogar, 8.75, stock 0, descripción Lámpara de escritorio).
- Captura 4: confirmación de inserción con formulario limpio.
- Captura 5: Table Editor > products mostrando los tres registros con su `user_id` y `created_at`.
- Captura 6: política INSERT en Database > Policies (o Authentication > Policies) con RLS activo y condición `auth.uid() = user_id`.
- Prueba nombre vacío, precio 0, stock -1 o 1.5, categoría vacía y credenciales incorrectas. Deben verse mensajes de error. Cierra sesión y comprueba que no se muestra el formulario de productos.
- Prueba opcional de seguridad: desde SQL Editor, como administrador, ejecuta `begin; set local role authenticated; select set_config('request.jwt.claim.sub', 'UUID_DE_USUARIO_A', true); insert into public.products (name, description, price, stock, category, user_id) values ('Prueba RLS','Prueba',1,0,'Otros','UUID_DE_USUARIO_B'); rollback;` reemplazando ambos UUID por dos usuarios reales y distintos. Debe fallar por RLS. Si la transacción queda abortada, ejecuta `rollback;`. No se debe usar una inserción normal como administrador para comprobar RLS.

## GitHub
Crea un repositorio vacío llamado `product-manager`. Desde la terminal del proyecto:
```sh
git init
git add .
git commit -m "Product Manager con Svelte y Supabase"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/product-manager.git
git push -u origin main
```
Entrega el enlace junto con las evidencias reales. El archivo `.env` está excluido por `.gitignore`.

## Archivos
- `src/lib/supabase.js`: cliente de Supabase.
- `src/lib/components/AuthForm.svelte`: registro e inicio de sesión.
- `src/lib/components/Navbar.svelte`: navegación y cierre de sesión.
- `src/lib/components/ProductForm.svelte`: validaciones e inserción.
- `src/routes/+page.svelte`: control de sesión y visibilidad de formularios.
- `supabase.sql`: tabla, permisos y política RLS.

No hay listado público de productos: la actividad solicita inserción, no lectura. Por eso se conceden únicamente permisos INSERT a usuarios autenticados. La política RLS impide insertar un `user_id` ajeno incluso si alguien modifica el código del navegador.
