
const AnkhInv = (() => {
  const qs = (objeto) => {
    const p = new URLSearchParams();
    Object.entries(objeto || {}).forEach(([k, v]) => { if (v !== undefined && v !== null && v !== '') p.set(k, v); });
    const texto = p.toString();
    return texto ? '?' + texto : '';
  };
  const get = (ruta) => AnkhApi.get(ruta);
  const post = (ruta, cuerpo) => AnkhApi.post(ruta, cuerpo);
  const put = (ruta, cuerpo) => AnkhApi.put(ruta, cuerpo);

  const formatoMoneda = new Intl.NumberFormat('es-CR', { style: 'currency', currency: 'CRC' });

  return {
  
    buscarProveedores: (filtro) => get('/Proveedor/Buscar' + qs(filtro)),
    obtenerProveedor: (id) => get('/Proveedor/' + id),
    crearProveedor: (proveedor) => post('/Proveedor', proveedor),
    actualizarProveedor: (id, proveedor) => put('/Proveedor/' + id, proveedor),
    historialProveedor: (id, filtro) => get(`/Proveedor/${id}/Historial` + qs(filtro)),

    registrarIngreso: (ingreso) => post('/Ingreso', ingreso),
    listarIngresos: (filtro) => get('/Ingreso' + qs(filtro)),
    obtenerIngreso: (id) => get('/Ingreso/' + id),
    anularIngreso: (id, motivo) => put(`/Ingreso/${id}/Anular`, { motivo }),

    listarInventario: (soloBajoMinimo) => get('/Inventario' + qs({ soloBajoMinimo: soloBajoMinimo ? 'true' : '' })),
    actualizarStockMinimo: (id, stockMinimo) => put(`/Inventario/${id}/StockMinimo`, { stockMinimo }),
    ajustarStock: (ajuste) => post('/Inventario/Ajuste', ajuste),
    listarSolicitudes: (estado) => get('/Inventario/Solicitudes' + qs({ estado })),
    resolverSolicitud: (id, aprobar) => put(`/Inventario/Solicitudes/${id}/Resolver`, { aprobar }),
    listarAlertas: (estado) => get('/Inventario/Alertas?estado=' + encodeURIComponent(estado === undefined ? 'Abierta' : estado)),
    resolverAlerta: (id) => put(`/Inventario/Alertas/${id}/Resolver`),
    verificarInventario: () => post('/Inventario/Verificar', {}),
    listarMovimientos: (idProducto) => get('/Inventario/Movimientos' + qs({ idProducto })),

    listarConteos: (estado) => get('/Inventario/Conteos' + qs({ estado })),
    programarConteo: (conteo) => post('/Inventario/Conteos/Programar', conteo),
    productosConteo: (idConteo, idCategoria) => get('/Inventario/Conteos/Productos' + qs({ idConteo, idCategoria })),
    registrarConteo: (conteo) => post('/Inventario/Conteos', conteo),

    listarVentas: (filtro) => get('/Venta' + qs(filtro)),
    detalleVenta: (id) => get(`/Venta/${id}/Detalle`),
    anularVenta: (id, motivo) => put(`/Venta/${id}/Anular`, { motivo }),
    emitirFactura: (id) => post(`/Venta/${id}/Factura`, {}),
    anularFactura: (id, motivo) => put(`/Venta/Facturas/${id}/Anular`, { motivo }),

    calcularVenta: (items, porcentajeDescuento) => post('/Venta/Calcular', { items, porcentajeDescuento }),
    confirmarVenta: (venta) => post('/Venta/Confirmar', venta),
    actualizarCliente: (idVenta, cliente) => put(`/Venta/${idVenta}/Cliente`, cliente),
    imprimirFactura: (idFactura, copia) => get(`/Venta/Facturas/${idFactura}/Imprimir` + qs({ copia: copia ? 'true' : '' })),
    buscarProductos: (texto) => get('/Producto/Buscar' + qs({ texto })),

    dashboardVentas: (filtro) => get('/Reporte/Dashboard' + qs(filtro)),
    reporteMovimientos: (filtro) => get('/Reporte/Movimientos' + qs(filtro)),
    descargarReporteMovimientos: (filtro) =>
      AnkhApi.descargar('/Reporte/Movimientos/Excel' + qs(filtro), `Movimientos_${filtro.desde}_${filtro.hasta}.xlsx`),

    listarNotificaciones: (estado) => get('/Inventario/Notificaciones' + qs({ estado })),
    leerNotificacion: (id) => put(`/Inventario/Notificaciones/${id}/Leer`),

    listarProductos: () => get('/Producto'),
    listarMarcas: () => get('/Marca'),
    listarCategorias: () => get('/Categoria'),

    util: {
      moneda: (valor) => formatoMoneda.format(Number(valor) || 0),
      fecha: (valor) => valor ? new Date(valor).toLocaleDateString('es-CR') : '—',
      fechaHora: (valor) => valor ? new Date(valor).toLocaleString('es-CR') : '—',
      fechaISO: (fecha) => { const p = (n) => String(n).padStart(2, '0'); return `${fecha.getFullYear()}-${p(fecha.getMonth() + 1)}-${p(fecha.getDate())}`; },

      info(elemento, texto) {
        elemento.textContent = texto;
        elemento.classList.remove('hidden', 'status-ok', 'status-error');
      },
      ocultar(elemento) { elemento.classList.add('hidden'); },
      opciones(lista, valor, texto, placeholder) {
        const cabecera = placeholder ? `<option value="">${AnkhApi.esc(placeholder)}</option>` : '';
        return cabecera + lista.map(x => `<option value="${AnkhApi.esc(valor(x))}">${AnkhApi.esc(texto(x))}</option>`).join('');
      },

      exigirRol(roles) {
        const sesion = AnkhApi.requiereSesion();
        if (!sesion) return null;
        if (!roles.includes(sesion.rol)) { window.location.href = 'index.html'; return null; }
        return sesion;
      }
    }
  };
})();
