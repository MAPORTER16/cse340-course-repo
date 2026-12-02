import db from './db.js'

/**
 * Signs a user up as a volunteer for a service project.
 * Signing up twice for the same project does nothing (ON CONFLICT DO NOTHING),
 * so a double click can't cause an error.
 * @param {number} userId - The id of the user who is volunteering.
 * @param {string} projectId - The id of the service project.
 */
const addVolunteer = async (userId, projectId) => {
    const query = `
        INSERT INTO project_volunteer (user_id, project_id)
        VALUES ($1, $2)
        ON CONFLICT (user_id, project_id) DO NOTHING;
    `;

    const queryParams = [userId, projectId];
    await db.query(query, queryParams);

    if (process.env.ENABLE_SQL_LOGGING === 'true') {
        console.log(`User ${userId} is now volunteering for project ${projectId}`);
    }
};

/**
 * Removes a user as a volunteer from a service project.
 * @param {number} userId - The id of the user.
 * @param {string} projectId - The id of the service project.
 */
const removeVolunteer = async (userId, projectId) => {
    const query = `
        DELETE FROM project_volunteer
        WHERE user_id = $1 AND project_id = $2;
    `;

    const queryParams = [userId, projectId];
    await db.query(query, queryParams);

    if (process.env.ENABLE_SQL_LOGGING === 'true') {
        console.log(`User ${userId} is no longer volunteering for project ${projectId}`);
    }
};

/**
 * Checks whether a user is signed up to volunteer for a service project.
 * @param {number} userId - The id of the user.
 * @param {string} projectId - The id of the service project.
 * @returns {boolean} True if the user is volunteering for the project.
 */
const isUserVolunteering = async (userId, projectId) => {
    const query = `
        SELECT 1
      FROM public.project_volunteer
      WHERE user_id = $1 AND project_id = $2;
    `;

    const queryParams = [userId, projectId];
    const result = await db.query(query, queryParams);

    return result.rows.length > 0;
};

/**
 * Gets every service project a user has signed up to volunteer for.
 * @param {number} userId - The id of the user.
 * @returns {object[]} The projects (with organization name), soonest first.
 */
const getProjectsByVolunteerId = async (userId) => {
    const query = `
        SELECT p.project_id, p.title, p.description, p.date, p.location,
            p.organization_id, o.name AS organization_name
      FROM public.project p
      JOIN public.project_volunteer pv ON p.project_id = pv.project_id
      JOIN public.organization o ON p.organization_id = o.organization_id
      WHERE pv.user_id = $1
      ORDER BY p.date;
    `;

    const queryParams = [userId];
    const result = await db.query(query, queryParams);

    return result.rows;
};

// Export the model functions
export { addVolunteer, removeVolunteer, isUserVolunteering, getProjectsByVolunteerId };
