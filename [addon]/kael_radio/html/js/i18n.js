// Locale strings from ox_lib (flattened keys such as "ui.connect").

let dictionary = {};

export function t(key, fallback) {
    return dictionary[key] ?? fallback ?? key;
}

/** Stores the dictionary and fills every [data-i18n*] element. */
export function setLocale(locale) {
    dictionary = locale && typeof locale === 'object' ? locale : {};
    document.querySelectorAll('[data-i18n]').forEach((el) => {
        const value = dictionary[el.dataset.i18n];
        if (value) el.textContent = value;
    });
    document.querySelectorAll('[data-i18n-title]').forEach((el) => {
        const value = dictionary[el.dataset.i18nTitle];
        if (value) el.title = value;
    });
    document.querySelectorAll('[data-i18n-placeholder]').forEach((el) => {
        const value = dictionary[el.dataset.i18nPlaceholder];
        if (value) el.placeholder = value;
    });
}
