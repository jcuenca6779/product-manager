<script>
  import { supabase } from '$lib/supabase';

  let name = $state('');
  let description = $state('');
  let price = $state(undefined);
  let stock = $state(undefined);
  let category = $state('');
  let busy = $state(false);
  let success = $state('');
  let errorMessage = $state('');
  const categories = ['Tecnología', 'Ropa', 'Alimentos', 'Hogar', 'Otros'];

  async function saveProduct(event) {
    event.preventDefault();
    success = '';
    errorMessage = '';

    if (!name.trim() || !description.trim() || !categories.includes(category)) {
      errorMessage = 'Completa el nombre, la descripción y la categoría.';
      return;
    }
    if (!Number.isFinite(price) || price <= 0) {
      errorMessage = 'El precio debe ser mayor que cero.';
      return;
    }
    if (!Number.isInteger(stock) || stock < 0 || stock > 2147483647) {
      errorMessage = 'El stock debe ser un número entero entre 0 y 2147483647.';
      return;
    }

    busy = true;
    try {
      // Obtenemos el usuario desde Supabase Auth, no desde un campo del formulario.
      const { data: { user }, error: authError } = await supabase.auth.getUser();
      if (authError || !user) throw new Error('No hay una sesión válida. Vuelve a iniciar sesión.');

      const { error } = await supabase.from('products').insert({
        name: name.trim(), description: description.trim(), price, stock, category,
        user_id: user.id
      });
      if (error) throw error;

      success = 'Producto registrado correctamente.';
      name = '';
      description = '';
      price = undefined;
      stock = undefined;
      category = '';
    } catch (error) {
      errorMessage = error.code === '42501'
        ? 'No tienes permiso para registrar productos. Revisa la sesión, los permisos y la política RLS.'
        : `No se pudo registrar el producto: ${error.message || 'Error desconocido'}`;
    } finally {
      busy = false;
    }
  }
</script>

<div class="card shadow-sm mx-auto" style="max-width: 680px;">
  <div class="card-body p-4">
    <h1 class="h4 mb-2">Registrar producto</h1>
    <p class="text-secondary">Completa los datos del nuevo producto.</p>
    {#if success}<div class="alert alert-success" role="status">{success}</div>{/if}
    {#if errorMessage}<div class="alert alert-danger" role="alert">{errorMessage}</div>{/if}
    <form onsubmit={saveProduct} novalidate>
      <fieldset disabled={busy}>
        <div class="mb-3">
          <label for="name" class="form-label">Nombre</label>
          <input id="name" class="form-control" type="text" bind:value={name} required />
        </div>
        <div class="mb-3">
          <label for="description" class="form-label">Descripción</label>
          <textarea id="description" class="form-control" rows="3" bind:value={description} required></textarea>
        </div>
        <div class="row">
          <div class="col-md-6 mb-3">
            <label for="price" class="form-label">Precio ($)</label>
            <input id="price" class="form-control" type="number" min="0" step="any" bind:value={price} required />
          </div>
          <div class="col-md-6 mb-3">
            <label for="stock" class="form-label">Stock</label>
            <input id="stock" class="form-control" type="number" min="0" step="1" bind:value={stock} required />
          </div>
        </div>
        <div class="mb-4">
          <label for="category" class="form-label">Categoría</label>
          <select id="category" class="form-select" bind:value={category} required>
            <option value="">Selecciona una categoría</option>
            {#each categories as item}<option value={item}>{item}</option>{/each}
          </select>
        </div>
        <button type="submit" class="btn btn-primary w-100">{busy ? 'Guardando...' : 'Guardar producto'}</button>
      </fieldset>
    </form>
  </div>
</div>
