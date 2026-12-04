<?php

const INVENTARIO_BLOQUEO_FOLIOS = 'refacciones_textilnet.checkout.movimientos';

function inventario_bloquear_folios(mysqli $conexion): bool {
    $fila = $conexion->execute_query('SELECT GET_LOCK(?, 5)', [INVENTARIO_BLOQUEO_FOLIOS])->fetch_row();
    return (int) ($fila[0] ?? 0) === 1;
}

function inventario_liberar_folios(mysqli $conexion): void {
    try {
        $conexion->execute_query('SELECT RELEASE_LOCK(?)', [INVENTARIO_BLOQUEO_FOLIOS]);
    } catch (mysqli_sql_exception $error) {
        error_log('No se pudo liberar el bloqueo de movimientos: MySQL ' . $error->getCode());
    }
}
