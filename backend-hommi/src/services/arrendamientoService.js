// Simulamos la base de datos esto esta mal la forma correcta
// es con lo mentodos almacenados
let arrendamientos = [
    { id: 1, Tipo: "Departamento" },
    { id: 2, Tipo: "Casa" }
];

export const getAll = () => {
    return arrendamientos;
};

export const getById = (id) => {
    return arrendamientos.find(a => a.id === id);
};

export const create = (data) => {
    const nuevo = { ...data, id: arrendamientos.length + 1 };
    arrendamientos.push(nuevo);
    return nuevo;
};

export const update = (id, data) => {
    const index = arrendamientos.findIndex(a => a.id === id);
    if (index === -1) return null;

    arrendamientos[index] = { 
        ...arrendamientos[index], 
        ...data 
    };
    return arrendamientos[index];
};

export const remove = (id) => {
    const index = arrendamientos.findIndex(a => a.id === id);
    if (index === -1) return false;

    arrendamientos.splice(index, 1);
    return true;
};