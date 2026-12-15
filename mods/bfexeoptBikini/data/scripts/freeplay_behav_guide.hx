import BaseFreeplay;

//Función que determina si la canción se muestra en la lista de canciones o no.
//Si no se implementa, es verdadero por defecto.
function doShow():Bool{
    return true
}

//Función que se llama al crear el menu, antes de crear nada visual.
function onCreate(shopState, baseFree:BaseFreeplay){

}

//Se llama en el update, incluye el parámetro "elapsed" para hacer cosas
//independientes del framerate. 
//Solo se ejecuta cuando la canción está seleccionada.
function update(elapsed:Float, shopState, baseFree:BaseFreeplay){

}

//Función que se llama tras crear el fondo pero antes de crear la UI.
//Todo objeto añadido al state aqui irá detras de la UI pero delante del fondo.
function postBgCreate(shopState, baseFree:BaseFreeplay){
    //Para añadir un objeto, se hace así
    shopState.add(objeto);
}

//Función que se llama tras crear la UI.
//Todo objeto añadido al state aquí irá delante de toda la UI.
function postUiCreate(shopState, baseFree:BaseFreeplay){
    //Para añadir un objeto, se hace así
    shopState.add(objeto);
}

//Función que se llama al seleccionar la cancion.
//LockId es un INT que muestra el estado de bloqueo de la cancion: 0 (blocked), 1 (unlocked), 2 (discovered).
function onSelect(shopState, baseFree:BaseFreeplay, lockId:Int){

}

//Función que se llama al deseleccionar la cancion.
//LockId es un INT que muestra el estado de bloqueo de la cancion: 0 (blocked), 1 (unlocked), 2 (discovered).
function onDeselect(shopState, baseFree:BaseFreeplay, lockId:Int){

}

//Función que se llama cuando empieza el movimiento de cámara de una cinemática de ojitos.
//Se recomienda usarla para fijar las variables "moveAmount" y "moveUpAmount" de baseFreeplay para cambiar
//el rumbo de la cámara si es necesario.
//Se ejecuta justo antes de empezar el tween de camara, asi que cualquier intento de cancelarlo fallará.
//Puedes usar un Timer para esperar un frame y cancelarlo si es necesario, o, lo que recomiendo, usar onEnter para escribir tu propia cinemática.
function onSongTransitionStarted(shopState, baseFree:BaseFreeplay){

}

//Se llama cuando acaba la transición de cámara, justo antes de comenzar la canción.
function onSongTransitionFinished(shopState, baseFree:BaseFreeplay){

}

//Función que se llama tras acabar la cinemática para cargar una canción de forma custom. Se usa en casos que
//requieran cambiar el funcionamiento de carga de la canción pero no la cinemática (por ejemplo, so retro).
function customLoad(baseFree:BaseFreeplay){

}

//Se llama al aceptar el entrar a la canción. Sobrescribe el comportamiendo de los diálogos.
//Si tan solo quieres hacer un mini evento al presionar accept, llama la función tryEnterSong() de shopState
//para devolverlo a su comportamiento normal.
function onAccept(shopState, baseFree:BaseFreeplay){
    
}

//Probablemente la función más confusa, no tocar si no sabes qué implica.
//Llamada (tras el diálogo respectivo de la canción) que sirve para overridear el comportamiento por defecto al entrar a una canción.
//Permite, por tanto, eliminar la cinemática de los ojitos e incluso hacer que una canción haga de todo menos entrar a una canción.
//Para asegurar una entrada correcta a la canción (compatible con videos intro, etc), usa la funciones de BaseFreeplay:
//"enterSong()" para llamar una cinemática de ojitos normal y típica del mod.
//"setupSong" para causar el cargado e inicio de la canción y titlecard sin cinematica de ojitos.
//En caso de no querer titlecard, el menú de la V2 tiene código para hacerlo en la función "getRetroVariant".
function onEnter(shopState, baseFree:BaseFreeplay){

}