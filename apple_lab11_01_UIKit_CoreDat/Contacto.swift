import Foundation
import CoreData

@objc(Contacto)
public class Contacto: NSManagedObject {
}

extension Contacto {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Contacto> {
        return NSFetchRequest<Contacto>(entityName: "Contacto")
    }

    @NSManaged public var nombre: String?
    @NSManaged public var telefono: String?
    @NSManaged public var direccion: String?
}
