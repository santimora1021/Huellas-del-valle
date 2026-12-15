"""Interfaz Gráfica de Usuario (GUI) en Tkinter para Clínica Veterinaria Huellas del Valle.
Se comunica únicamente con HuellasDelValleOracleDAO (0 sentencias SQL directas)."""
import tkinter as tk
from tkinter import ttk, messagebox

class HuellasDelValleApp(tk.Tk):
    def __init__(self, dao=None):
        super().__init__()
        self.dao = dao
        self.title("Clínica Veterinaria Huellas del Valle — Sistema Oracle PL/SQL")
        self.geometry("920x600")
        self.configure(bg="#F8FAFC")
        self._build_ui()

    def _build_ui(self):
        hdr = tk.Frame(self, bg="#1B365D", height=58)
        hdr.pack(fill="x")
        tk.Label(hdr, text="🐾 Clínica Veterinaria Huellas del Valle · Santo Domingo de Heredia",
                 bg="#1B365D", fg="#FFFFFF", font=("Segoe UI", 14, "bold")).pack(side="left", padx=16, pady=12)

        nb = ttk.Notebook(self)
        nb.pack(fill="both", expand=True, padx=14, pady=12)

        # Pestaña 1: Propietarios y Mascotas
        tab_prop = ttk.Frame(nb)
        nb.add(tab_prop, text="Propietarios y Mascotas")
        frm = ttk.LabelFrame(tab_prop, text="Registrar Propietario (vía sp_insertar_propietario)", padding=10)
        frm.pack(fill="x", padx=10, pady=8)

        self.e_ced = ttk.Entry(frm, width=18)
        self.e_nom = ttk.Entry(frm, width=28)
        self.e_tel = ttk.Entry(frm, width=15)
        self.e_cor = ttk.Entry(frm, width=26)
        self.e_dir = ttk.Entry(frm, width=36)

        for col, (lbl, ent) in enumerate([("Cédula:", self.e_ced), ("Nombre completo:", self.e_nom), ("Teléfono:", self.e_tel), ("Correo:", self.e_cor)]):
            ttk.Label(frm, text=lbl).grid(row=0, column=col*2, padx=4, pady=4, sticky="w")
            ent.grid(row=0, column=col*2+1, padx=4, pady=4)
        ttk.Label(frm, text="Dirección:").grid(row=1, column=0, padx=4, pady=4, sticky="w")
        self.e_dir.grid(row=1, column=1, columnspan=3, padx=4, pady=4, sticky="we")
        ttk.Button(frm, text="Guardar Propietario", command=self.guardar_propietario).grid(row=1, column=5, padx=6)

        # Pestaña 2: Agenda de Citas
        tab_citas = ttk.Frame(nb)
        nb.add(tab_citas, text="Agenda de Citas y Consultas")
        ttk.Label(tab_citas, text="Gestión de citas sin traslapes (invoca pkg_agenda_citas y sp_registrar_cita)", font=("Segoe UI", 10, "bold")).pack(anchor="w", padx=12, pady=10)

        # Pestaña 3: Facturación e Inventario
        tab_fac = ttk.Frame(nb)
        nb.add(tab_fac, text="Facturación e Inventario")
        ttk.Label(tab_fac, text="Facturación automática con IVA 13% y descuento de stock vía triggers (sp_generar_factura)", font=("Segoe UI", 10, "bold")).pack(anchor="w", padx=12, pady=10)

    def guardar_propietario(self):
        if not self.e_ced.get().strip() or not self.e_nom.get().strip():
            messagebox.showwarning("Validación", "Complete cédula y nombre.")
            return
        if self.dao:
            new_id = self.dao.registrar_propietario(self.e_ced.get(), self.e_nom.get(), self.e_tel.get(), self.e_cor.get(), self.e_dir.get())
            messagebox.showinfo("Oracle PL/SQL", f"Propietario registrado con ID: {new_id}")
        else:
            messagebox.showinfo("Modo Demo", "Invocación simulada a sp_insertar_propietario.")

if __name__ == "__main__":
    app = HuellasDelValleApp()
    app.mainloop()
