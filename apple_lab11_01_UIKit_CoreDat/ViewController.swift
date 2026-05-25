import UIKit
import CoreData

class ViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    // Outlet conectado al UITableView del storyboard
    @IBOutlet weak var TablaContacto: UITableView!
    
    // Arreglo que almacena los contactos obtenidos desde Core Data
    var contactos = [Contacto]()
    
    // MARK: - UITableViewDataSource
    
    // Metodo requerido por UITableViewDataSource para definir el numero de filas en la tabla
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contactos.count
    }

    // Metodo requerido por UITableViewDataSource para configurar cada celda de la tabla
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let celda = TablaContacto.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        celda.textLabel?.text = contactos[indexPath.row].nombre
        celda.detailTextLabel?.text = "\(contactos[indexPath.row].telefono ?? \"\") | \(contactos[indexPath.row].direccion ?? \"\")"
        return celda
    }

    // MARK: - Core Data

    // Funcion que obtiene el contexto de Core Data para lectura y escritura
    func conexion() -> NSManagedObjectContext {
        let delegate = UIApplication.shared.delegate as! AppDelegate
        return delegate.persistentContainer.viewContext
    }

    // Funcion que carga los contactos almacenados en Core Data
    func cargarInfoCoreData() {
        let contexto = conexion()
        let fetchRequest: NSFetchRequest<Contacto> = Contacto.fetchRequest()

        do {
            contactos = try contexto.fetch(fetchRequest)
        } catch {
            print("Error al cargar la BD")
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        cargarInfoCoreData()
        
        // Asignar delegate y dataSource
        TablaContacto.delegate = self
        TablaContacto.dataSource = self
    }

    // MARK: - Accion del Bar Button Item

    @IBAction func agregarContacto(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(title: "Agregar Contacto",
                                      message: "Nuevo Contacto",
                                      preferredStyle: .alert)

        alert.addTextField { nombreAlert in
            nombreAlert.placeholder = "Nombre"
        }

        alert.addTextField { telefonoAlert in
            telefonoAlert.placeholder = "Telefono"
        }

        alert.addTextField { direccionAlert in
            direccionAlert.placeholder = "Direccion"
        }

        let actionAceptar = UIAlertAction(title: "Aceptar", style: .default) { _ in
            guard let nombreAlert = alert.textFields?.first?.text,
                  let telefonoAlert = alert.textFields?[1].text,
                  let direccionAlert = alert.textFields?.last?.text else { return }

            let contexto = self.conexion()
            let entidadContacto = NSEntityDescription.insertNewObject(forEntityName: "Contacto", into: contexto) as! Contacto

            entidadContacto.nombre = nombreAlert
            entidadContacto.telefono = telefonoAlert
            entidadContacto.direccion = direccionAlert

            do {
                try contexto.save()
                self.cargarInfoCoreData()
            } catch {
                print("Error al guardar el dato")
            }

            self.TablaContacto.reloadData()
        }

        let actionCancelar = UIAlertAction(title: "cancelar", style: .default, handler: nil)

        alert.addAction(actionAceptar)
        alert.addAction(actionCancelar)
        present(alert, animated: true, completion: nil)
    }

    // Funcion para eliminar un contacto especifico dado su indice en la tabla
    func eliminarContacto(at indexPath: IndexPath) {
        let contexto = conexion()
        let contactoEliminar = contactos[indexPath.row]

        contexto.delete(contactoEliminar)

        do {
            try contexto.save()
            contactos.remove(at: indexPath.row)
            TablaContacto.deleteRows(at: [indexPath], with: .automatic)
        } catch {
            print("Error al eliminar: \(error)")
        }
    }

    // Metodo para permitir la eliminacion de filas en la tabla deslizando hacia la izquierda
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle,
                   forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            eliminarContacto(at: indexPath)
        }
    }
}
