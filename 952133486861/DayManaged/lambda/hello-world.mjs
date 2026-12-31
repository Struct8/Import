export const handler = async (event) => {
    console.log(JSON.stringify(event));

    const name = event.name || 'World';

    return { response: `Hello ${name}` };
};
